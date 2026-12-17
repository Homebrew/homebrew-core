class Chapel < Formula
  include Language::Python::Shebang

  desc "Programming language for productive parallel computing at scale"
  homepage "https://chapel-lang.org/"
  url "https://github.com/chapel-lang/chapel/releases/download/2.11.0/chapel-2.11.0.tar.gz"
  sha256 "f2d1da4c61eeb3d94e5b24710689fd40c167f2c81a123a90bde7b5d063562884"
  license "Apache-2.0"
  head "https://github.com/chapel-lang/chapel.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "594562c3702694eaf5d27027ad1e3d03e02680cb6b268958fc14acd003d50953"
    sha256 arm64_golden_gate: "ed5c58dc8c45515cd39b22fa996b4deefaec33676f425bc7c539f90b323ff9e1"
    sha256 arm64_tahoe:       "0f61be4ab8c4a66d938ae5b062fa2afd46e3db17563c2ca0dde235bfed0bd544"
    sha256 arm64_sequoia:     "d0ee5da5a60d7d1e8aa289ae4316c5e2f91c13a63b48f7417426ff144ceadf7a"
    sha256 arm64_linux:       "0c8af29cd7d2ddc6a5868d91a15eb2926a4c17e8909ea01a7bc1593a3ed837c9"
    sha256 x86_64_linux:      "822b084e600c29c212114406d8d9ee8ff014dfd7e08805e6ea2fa936f4d52f11"
  end

  depends_on "cmake"
  depends_on "gmp"
  depends_on "hwloc"
  depends_on "jemalloc"
  depends_on "llvm"
  depends_on "pkgconf"
  depends_on "python@3.15"

  def llvm
    dep("llvm").to_formula
  end

  # determine the C backend to use based on the system
  def cbackend
    on_macos do
      return "clang"
    end
    on_linux do
      return "gnu"
    end
  end

  def install
    # Always detect Python used as dependency rather than needing aliased Python formula
    inreplace "util/config/find-python.sh", /^(for cmd in )(python3 )/, "\\1#{python3.basename} \\2"

    # We link jemalloc dynamically, so its `Libs.private` only adds a duplicate C++ runtime
    inreplace "util/chplenv/chpl_jemalloc.py",
              'pkgconfig_get_system_link_args("jemalloc")',
              'pkgconfig_get_system_link_args("jemalloc", static=False)'

    # a lot of scripts have a python3 or python shebang, which does not point to python3.12 anymore
    Pathname.glob("**/*.py") do |pyfile|
      rewrite_shebang detected_python_shebang, pyfile
    end

    libexec.install Dir["*"]
    # Chapel uses this ENV to work out where to install.
    ENV["CHPL_HOME"] = libexec
    ENV["CHPL_GMP"] = "system"

    # This ENV avoids a problem where cmake cache is invalidated by subsequent make calls
    ENV["CHPL_CMAKE_USE_CC_CXX"] = "1"
    ENV["CHPL_CMAKE_PYTHON"] = python3

    # This ENV avoids issues with GASNet picking up the wrong linker
    ENV["CHPL_IGNORE_GASNET_LD"] = "1"

    # don't try to set CHPL_LLVM_GCC_PREFIX since the llvm
    # package should be configured to use a reasonable GCC
    (libexec/"chplconfig").write <<~EOS
      CHPL_RE2=bundled
      CHPL_GMP=system
      CHPL_TARGET_MEM=jemalloc
      CHPL_TARGET_JEMALLOC=system
      CHPL_HWLOC=system
      CHPL_LLVM=system
      CHPL_LLVM_CONFIG=#{llvm.opt_bin}/llvm-config
      CHPL_LLVM_GCC_PREFIX=none
      CHPL_RUNTIME_CPU=none
      CHPL_TARGET_CPU=native
    EOS

    if OS.linux?
      # we get strange build errors when trying to build with libunwind on linux
      # the bundled build gets weird linking errors. this seems to be the fault
      # of the homebrew build environment. we also cant use the system libunwind
      # due to it being keg-only and not found by default.
      # for now, disable stack unwinding with linuxbrew
      (libexec/"chplconfig").append_lines <<~EOS
        CHPL_UNWIND=none
      EOS
    end

    gasnet_substrates = ["udp", "smp"]
    gasnet_cfg_options = "--disable-auto-conduit-detect --enable-udp --enable-smp"
    # By default GASNet uses POSIX shared memory, which lives in /dev/shm.
    # On Linux this is frequently too small (e.g. 64MB in Docker containers),
    # which starves the GASNet segment. Use SystemV shared memory instead.
    # macOS has no /dev/shm and very small default SystemV limits, so keep
    # the POSIX default there.
    gasnet_cfg_options += " --disable-pshm-posix --enable-pshm-sysv" if OS.linux?

    # Must be built from within CHPL_HOME to prevent build bugs.
    # https://github.com/Homebrew/legacy-homebrew/pull/35166
    cd libexec do
      system "./util/printchplenv", "--all"
      ["none", "pic"].each do |lib_pic|
        ["llvm", cbackend].each do |target_compiler|
          with_env(CHPL_LIB_PIC: lib_pic, CHPL_TARGET_COMPILER: target_compiler) do
            system "make"

            # gnu with GASNet requires https://github.com/chapel-lang/chapel/issues/27652
            next if target_compiler == "gnu"

            gasnet_substrates.each do |substrate|
              with_env(
                CHPL_COMM:               "gasnet",
                CHPL_COMM_SUBSTRATE:     substrate,
                CHPL_GASNET_CFG_OPTIONS: gasnet_cfg_options,
              ) do
                system "make"
              end
            end
          end
        end
      end
      with_env(CHPL_LOCALE_MODEL: "gpu", CHPL_GPU: "cpu") do
        system "make"
      end

      with_env(CHPL_PIP_FROM_SOURCE: "1") do
        system "make", "chpldoc"
        system "make", "c2chapel"
        system "make", "chplcheck"
        system "make", "chpl-language-server"
      end
      system "make", "mason"
      system "make", "cleanall"

      rm_r("third-party/llvm/llvm-src/")
      rm_r("third-party/llvm/cmake")
      rm_r("third-party/llvm/libc")
      rm_r("third-party/llvm/third-party")
      rm_r("third-party/gasnet/gasnet-src/")
      rm_r("third-party/libfabric/libfabric-src/")
      rm_r("third-party/libunwind/libunwind-src/")
      rm_r("third-party/gmp/gmp-src/")
      rm_r("third-party/qthread/qthread-src/")

      #
      # the following makes sure GASNet doesn't pickup incorrect paths during the build
      #
      # clobber the gasnet include
      rm_r Dir.glob("third-party/gasnet/install/**/include")
      # clobber GASNET_CC=, GASNET_CXX=, and GASNET_LD= from the *.pc files
      gasnet_pc_files = Dir.glob("third-party/gasnet/install/**/lib/pkgconfig/gasnet-*-par.pc")
      gasnet_pc_files.each do |pc_file|
        inreplace pc_file, /^GASNET_CC=.*$/, ""
        inreplace pc_file, /^GASNET_CXX=.*$/, ""
        inreplace pc_file, /^GASNET_LD=.*$/, ""
      end
      # remove the gasnet_tools-par.pc files
      rm_r Dir.glob("third-party/gasnet/install/**/lib/pkgconfig/gasnet_tools-par.pc")
    end

    # Install chpl and other binaries (e.g. chpldoc) into bin/ as exec scripts.
    platform = if OS.linux? && Hardware::CPU.is_64_bit?
      target_arch = Hardware::CPU.arm? ? "aarch64" : Hardware::CPU.arch
      "linux64-#{target_arch}"
    else
      "#{OS.kernel_name.downcase}-#{Hardware::CPU.arch}"
    end

    bin.install libexec.glob("bin/#{platform}/*")
    bin.env_script_all_files libexec/"bin"/platform, CHPL_HOME: libexec, CHPL_IGNORE_GASNET_LD: 1
    man1.install_symlink libexec.glob("man/man1/*.1")
    (lib/"cmake/chpl").install libexec.glob("lib/cmake/chpl/*")

    chplrun_udp = libexec/"bin"/platform/"chplrun-udp"
    chplrun_udp.write <<~BASH
      #!/bin/bash
      GASNET_SPAWNFN=L \
      GASNET_ROUTE_OUTPUT=0 \
      GASNET_QUIET=Y \
      GASNET_MASTERIP=127.0.0.1 \
      GASNET_WORKERIP=127.0.0.0 \
      CHPL_RT_OVERSUBSCRIBED=yes \
      exec "$@"
    BASH
    chplrun_udp.chmod 0755
    bin.install_symlink chplrun_udp => "chplrun-udp"
  end

  def caveats
    <<~EOS
      By default, compiled Chapel programs will be single-locale only. There are
      two ways to compile and run multi-locale Chapel programs locally:

      Compile your program with:
        `chpl --comm=gasnet --comm-substrate=smp`
      And then run it normally.

      OR

      Compile your program with:
        `chpl --comm=gasnet --comm-substrate=udp`
      And then run it with:
        `chplrun-udp ./your_program_name`

      To simulate GPU execution, you can compile your program with:
        `chpl --locale-model=gpu --gpu=cpu`
    EOS
  end

  test do
    ENV["CHPL_HOME"] = libexec
    ENV["CHPL_INCLUDE_PATH"] = HOMEBREW_PREFIX/"include"
    ENV["CHPL_LIB_PATH"] = HOMEBREW_PREFIX/"lib"
    ENV["CHPL_IGNORE_GASNET_LD"] = "1"
    ENV["CHPL_RT_SILENCE_UNUSED_CORES"] = "1"
    ENV["CHPL_START_TEST_ARGS"] = "--test-root #{testpath}"

    cd libexec do
      ["none", "pic"].each do |lib_pic|
        ["llvm", cbackend].each do |target_compiler|
          with_env(CHPL_LIB_PIC: lib_pic, CHPL_TARGET_COMPILER: target_compiler) do
            system "util/test/checkChplInstall"
            # gnu with GASNet requires https://github.com/chapel-lang/chapel/issues/27652
            next if target_compiler == "gnu"

            with_env(
              CHPL_COMM:              "gasnet",
              CHPL_COMM_SUBSTRATE:    "udp",
              GASNET_SPAWNFN:         "L",
              GASNET_ROUTE_OUTPUT:    "0",
              GASNET_QUIET:           "Y",
              GASNET_MASTERIP:        "127.0.0.1",
              GASNET_WORKERIP:        "127.0.0.0",
              CHPL_RT_OVERSUBSCRIBED: "yes",
            ) do
              system "util/test/checkChplInstall"
            end
            # smp co-locales each need their own core, and CI runners may only
            # have 2 cores, so cap the number of locales
            with_env(
              CHPL_COMM:              "gasnet",
              CHPL_COMM_SUBSTRATE:    "smp",
              CHPL_CHECK_MAX_LOCALES: "2",
            ) do
              system "util/test/checkChplInstall"
            end
          end
        end
      end
      with_env(CHPL_LOCALE_MODEL: "gpu", CHPL_GPU: "cpu") do
        system "util/test/checkChplInstall"
      end
      system "util/test/checkChplDoc"
    end
    system bin/"chpl", "--print-passes", "--print-commands", libexec/"examples/hello.chpl"
    system bin/"chpl", "--target-compiler", cbackend, "--print-passes",
           "--print-commands", libexec/"examples/hello.chpl"
    system bin/"chpldoc", "--version"
    system bin/"mason", "--version"

    system bin/"c2chapel", "--version"

    # Test chplcheck, if it works CLS probably does too.
    # chpl-language-server will hang indefinitely waiting for a LSP client
    system bin/"chplcheck", "--list-rules"
    system bin/"chplcheck", libexec/"examples/hello.chpl"
  end
end
