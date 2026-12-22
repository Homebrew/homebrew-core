require "os/linux/glibc"

class GlibcBaseRequirement < Requirement
  def message
    tool = self.class::TOOL
    version = self.class::VERSION
    <<~EOS
      #{[tool, version].compact.join(" ")} is required to build glibc.
      Install #{tool} with your host package manager if you have sudo access:
        sudo apt-get install #{tool}
        sudo yum install #{tool}
    EOS
  end

  def display_s
    "#{self.class::TOOL} #{self.class::VERSION}".strip
  end
end

class GawkRequirement < GlibcBaseRequirement
  fatal true
  satisfy(build_env: false) { which(TOOL).present? }
  TOOL = "gawk".freeze
  VERSION = "3.0 (or later)".freeze
end

class MakeRequirement < GlibcBaseRequirement
  fatal true
  satisfy(build_env: false) { which(TOOL).present? }
  TOOL = "make".freeze
  VERSION = "3.79 (or later)".freeze
end

class SedRequirement < GlibcBaseRequirement
  fatal true
  satisfy(build_env: false) { which(TOOL).present? }
  TOOL = "sed".freeze
  VERSION = nil
end

class LinuxKernelRequirement < Requirement
  fatal true

  MINIMUM_LINUX_KERNEL_VERSION = "2.6.0".freeze

  satisfy(build_env: false) do
    OS.kernel_version >= MINIMUM_LINUX_KERNEL_VERSION
  end

  def message
    <<~EOS
      Linux kernel version #{MINIMUM_LINUX_KERNEL_VERSION} or later is required by glibc.
      Your system has Linux kernel version #{OS.kernel_version}.
    EOS
  end

  def display_s
    "Linux kernel #{MINIMUM_LINUX_KERNEL_VERSION} (or later)"
  end
end

class GlibcAT213 < Formula
  desc "GNU C Library"
  homepage "https://www.gnu.org/software/libc/"
  url "https://ftpmirror.gnu.org/glibc/glibc-2.13.tar.gz"
  mirror "https://ftp.gnu.org/gnu/glibc/glibc-2.13.tar.gz"
  sha256 "bd90d6119bcc2898befd6e1bbb2cb1ed3bb1c2997d5eaa6fdbca4ee16191a906"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]
  revision 1

  livecheck do
    skip "versioned formula is pinned to specific version"
  end

  bottle do
    rebuild 1
    manifest_sha256 "e88b2d927f616190cb96c94e522876a58a19f4968be851b9fcd7594cdced237a"
    sha256 x86_64_linux: "31d20a8fdda7a0a2cbe777d1339c9972ef50166bc5141445feb509043ac6ec48"
  end

  keg_only "it can shadow system glibc if linked"

  depends_on GawkRequirement => :build
  depends_on "linux-headers@4.4" => :build
  depends_on MakeRequirement => :build
  depends_on SedRequirement => :build
  depends_on arch: :x86_64
  depends_on :linux
  depends_on LinuxKernelRequirement

  # Fix getconf files having random bytes at the end of their names.
  # Backport of patch included in 2.16.
  patch do
    file "Patches/glibc/2.13-getconf.diff"
  end

  deny_network_access!

  def install
    # Fix checking version of gcc-5 5.4.0, bad
    inreplace "configure", "3.4* | 4.[0-9]* )", "3.4* | [4-9].* | 1[0-3].*)"

    # Fix checking version of make... 4.1, bad
    inreplace "configure", "3.79* | 3.[89]*)", "3.79* | 3.[89]* | 4.*)"

    # Fix configure: error: linker with -z relro support required
    inreplace "configure", 'grep "z relro" 1>&5', 'grep "z relro" 1>&5;true'

    # Fix error: inlining failed in call to always_inline function not inlinable
    # See https://www.yonch.com/tech/78-compiling-glibc
    ENV.append_to_cflags "-U_FORTIFY_SOURCE"

    # Fix multiple definition of __libc_multiple_libcs and _dl_addr_inside_object
    # See https://www.yonch.com/tech/78-compiling-glibc
    ENV.append_to_cflags "-fno-stack-protector"

    # Fix rtld.c: Error: operand type mismatch for `movq' with GCC 13
    # Backport of:
    # https://sourceware.org/git/?p=glibc.git;a=commit;h=b1ec623ed50bb8c7b9b6333fa350c3866dbde87f
    inreplace "nptl/sysdeps/x86_64/tls.h", "IMM_MODE ((unsigned long int) value)", '"er" ((unsigned long int) value)'

    # Fix undefined reference to `_dl_find_object' in the static `sln` and
    # `ldconfig`: GCC 12 and newer's libgcc_eh.a finds unwind information with
    # this glibc 2.35 function. They only unwind to print a backtrace on a
    # fatal error, so report that there is none.
    %w[sln ldconfig].each do |program|
      (buildpath/"elf/#{program}.c").append_lines "int _dl_find_object (void *pc, void *result) { return -1; }"
    end

    # Setting RPATH breaks glibc.
    %w[
      LDFLAGS LD_LIBRARY_PATH LD_RUN_PATH LIBRARY_PATH
      HOMEBREW_DYNAMIC_LINKER HOMEBREW_LIBRARY_PATHS HOMEBREW_RPATH_PATHS
    ].each { |x| ENV.delete x }

    # Fix relocation R_X86_64_32S against symbol `__libc_csu_fini' can not be
    # used when making a PIE object; recompile with -fPIE
    # See https://sourceware.org/pipermail/libc-alpha/2020-March/111688.html
    ENV.append "LDFLAGS", "-no-pie"

    # Use brewed ld.so.preload rather than the host's /etc/ld.so.preload
    inreplace "elf/rtld.c", '= "/etc/ld.so.preload";', "= \"#{prefix}/etc/ld.so.preload\";"

    mkdir "build" do
      linux_headers_include = dep("linux-headers").opt_include
      args = [
        "--disable-debug",
        "--disable-dependency-tracking",
        "--disable-silent-rules",
        "--prefix=#{prefix}",
        "--without-selinux",
        "--with-headers=#{linux_headers_include}",
      ]
      system "../configure", *args
      system "make", "all"
      system "make", "install"
      prefix.install_symlink "lib" => "lib64"
    end

    # Fix quoting of filenames that contain @
    inreplace [lib/"libc.so", lib/"libpthread.so"], %r{(#{Regexp.escape(prefix)}/\S*) }, '"\1" '

    # Remove executables/dylibs that link with system libnsl
    [
      sbin/"nscd",
      lib/"libnss_nisplus-2.13.so",
      lib/"libnss_compat-2.13.so",
      lib/"libnss_nis-2.13.so",
    ].each(&:unlink)
  end

  post_install_steps do
    configure_glibc_runtime
  end

  test do
    assert_match "Usage", shell_output("#{lib}/ld-#{version}.so 2>&1", 127)
    safe_system lib/"libc-#{version}.so", "--version"
    safe_system bin/"locale", "--version"
  end
end
