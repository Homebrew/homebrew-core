class Guile < Formula
  desc "GNU Ubiquitous Intelligent Language for Extensions"
  homepage "https://www.gnu.org/software/guile/"
  url "https://ftpmirror.gnu.org/guile/guile-3.0.12.tar.xz"
  mirror "https://ftp.gnu.org/gnu/guile/guile-3.0.12.tar.xz"
  sha256 "3054cf7d383eb94c3e197e0cfb1389c3da07d2259a918a4166eb257badba5359"
  license "LGPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "7efb5f12077c0c0f665c1f5e9c29671c625a191ffb1b204c2bebe6dd83394bdd"
    sha256 arm64_golden_gate: "d9961dd7ff57d10025a663d5edc81bbe443a944c9eb0d0357e60c7f5953e2eb1"
    sha256 arm64_tahoe:       "9094414aeaad5518fb86a166b29337082b124bd67cab7d835f774e665198d1cb"
    sha256 arm64_sequoia:     "c5ed470afe2a42dac0640e1d4a7e0cd34a1a06b3b4b7d107d12ed3b49687331f"
    sha256 arm64_linux:       "0a7fc2c10bae767949bb3c99af232b0e633fb0c8847123a6de33ea16e9ff37e9"
    sha256 x86_64_linux:      "b7e7e43ec65a494d994073078b4bf24c954ea5a9f2ec8836d5ac2741b118bb4c"
  end

  head do
    url "https://git.savannah.gnu.org/git/guile.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
    uses_from_macos "flex" => :build

    on_system :linux, macos: :ventura_or_newer do
      depends_on "texinfo" => :build
    end
  end

  depends_on "gnu-sed" => :build
  depends_on "bdw-gc"
  depends_on "gmp"
  depends_on "libtool"
  depends_on "libunistring"
  depends_on "pkgconf" # guile-config is a wrapper around pkg-config.
  depends_on "readline"

  uses_from_macos "gperf"
  uses_from_macos "libffi"
  uses_from_macos "libxcrypt"

  deny_network_access!

  def install
    # So we can find libraries with (dlopen).
    ENV.append "LDFLAGS", "-Wl,-rpath,#{HOMEBREW_PREFIX}/lib"

    # Avoid superenv shim
    inreplace "meta/guile-config.in", "@PKG_CONFIG@", formula_opt_bin("pkgconf")/"pkg-config"

    system "./autogen.sh" unless build.stable?

    system "./configure", "--disable-nls",
                          "--with-libreadline-prefix=#{formula_opt_prefix("readline")}",
                          "--with-libgmp-prefix=#{formula_opt_prefix("gmp")}",
                          *std_configure_args
    system "make", "install"

    # A really messed up workaround required on macOS --mkhl
    Pathname.glob("#{lib}/*.dylib") do |dylib|
      lib.install_symlink dylib.basename => "#{dylib.basename(".dylib")}.so"
    end

    # This is either a solid argument for guile including options for
    # --with-xyz-prefix= for libffi and bdw-gc or a solid argument for
    # Homebrew automatically removing Cellar paths from .pc files in favour
    # of opt_prefix usage everywhere.
    inreplace lib/"pkgconfig/guile-3.0.pc" do |s|
      s.gsub! Formula["bdw-gc"].prefix.realpath, formula_opt_prefix("bdw-gc")
      s.gsub! Formula["libffi"].prefix.realpath, formula_opt_prefix("libffi") unless OS.mac?
    end

    (share/"gdb/auto-load").install Dir["#{lib}/*-gdb.scm"]
  end

  post_install_steps do
    mkdir_p "{{HOMEBREW_PREFIX}}/lib/guile/3.0/site-ccache"
    mkdir_p "{{HOMEBREW_PREFIX}}/lib/guile/3.0/extensions"
    mkdir_p "{{HOMEBREW_PREFIX}}/share/guile/site/3.0"
  end

  def caveats
    <<~EOS
      Guile libraries can now be installed here:
          Source files: #{HOMEBREW_PREFIX}/share/guile/site/3.0
        Compiled files: #{HOMEBREW_PREFIX}/lib/guile/3.0/site-ccache
            Extensions: #{HOMEBREW_PREFIX}/lib/guile/3.0/extensions

      Add the following to your .bashrc or equivalent:
        export GUILE_LOAD_PATH="#{HOMEBREW_PREFIX}/share/guile/site/3.0"
        export GUILE_LOAD_COMPILED_PATH="#{HOMEBREW_PREFIX}/lib/guile/3.0/site-ccache"
        export GUILE_SYSTEM_EXTENSIONS_PATH="#{HOMEBREW_PREFIX}/lib/guile/3.0/extensions"
    EOS
  end

  test do
    hello = testpath/"hello.scm"
    hello.write <<~SCHEME
      (display "Hello World")
      (newline)
    SCHEME

    ENV["GUILE_AUTO_COMPILE"] = "0"

    system bin/"guile", hello
  end
end
