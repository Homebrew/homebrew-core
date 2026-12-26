class MinimalRacket < Formula
  desc "Modern programming language in the Lisp/Scheme family"
  homepage "https://racket-lang.org/"
  url "https://mirror.racket-lang.org/installers/9.4/racket-minimal-9.4-src.tgz"
  sha256 "2e6d2297a300c960a63001999dfb6a88300d8fc6f75e4a31e469c35a706a3cf3"
  license any_of: ["MIT", "Apache-2.0"]

  # File links on the download page are created using JavaScript, so we parse
  # the filename from a string in an object. We match the version from the
  # "Unix Source + built packages" option, as the `racket-minimal` archive is
  # only found on the release page for a given version (e.g., `/releases/8.0/`).
  livecheck do
    url "https://download.racket-lang.org/"
    regex(/["'][^"']*?racket(?:-minimal)?[._-]v?(\d+(?:\.\d+)+)-src\.t/i)
  end

  bottle do
    manifest_sha256 "35c6151ec32f811d93a0fe09dbccdbf5717bd166d89b37cb2bc92e1a0850bb74"
    sha256 arm64_golden_gate: "0c5a5224fe49c0a10e01b2d9afa30e321a509ea4d89227243eb2d36e6572bf9d"
    sha256 arm64_tahoe:       "4e93e2c8a4e6703816c4f08cd99901a28d6ae45813c9096f7378d9db0327c487"
    sha256 arm64_sequoia:     "d0d36b0752d0a6fabb0984612d761b401b9987f687c2d3ed04cddae02ce603f2"
    sha256 arm64_linux:       "536b341896a1eaf9d7f7bd4a3cb86678f158efc5f887e3903edc936226fc78c5"
    sha256 x86_64_linux:      "5205a6ceb7e5ec0b70e7872b7c2c9312fb2d7beaa13736cb884127a0e560c7fd"
  end

  depends_on "openssl@4"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # these two files are amended when (un)installing packages
  skip_clean "lib/racket/launchers.rktd", "lib/racket/mans.rktd"

  # Formula needs to download bootstrap resources
  allow_network_access! :build

  def openssl = dep("openssl").name

  def install
    openssl_version = Formula[openssl].version.major

    # configure racket's package tool (raco) to do the Right Thing
    # see: https://docs.racket-lang.org/raco/config-file.html
    inreplace "etc/config.rktd", /\)\)\n$/, ") (default-scope . \"installation\"))\n"

    # Prioritise OpenSSL 4 over OpenSSL 1.1.
    inreplace %w[libssl.rkt libcrypto.rkt].map { |file| buildpath/"collects/openssl"/file },
              /"(?:1\.1|3)"/, "\"#{openssl_version}\""

    cd "src" do
      args = %W[
        --disable-debug
        --disable-dependency-tracking
        --enable-origtree=no
        --enable-macprefix
        --prefix=#{prefix}
        --mandir=#{man}
        --sysconfdir=#{etc}
        --enable-useprefix
      ]

      ENV["LDFLAGS"] = "-rpath #{formula_opt_lib(openssl)}"
      ENV["LDFLAGS"] = "-Wl,-rpath=#{formula_opt_lib(openssl)}" if OS.linux?

      system "./configure", *args
      system "make"
      system "make", "install"

      # Link to the Homebrew ssl libraries, overwriting the bundled libraries
      if OS.mac?
        racket_libdir = lib/"racket"

        %W[libssl.#{openssl_version}.dylib libcrypto.#{openssl_version}.dylib].each do |dylib|
          path = racket_libdir/dylib
          path.unlink if path.exist?
        end

        ln_s formula_opt_lib(openssl)/"libssl.#{openssl_version}.dylib",
          racket_libdir/"libssl.#{openssl_version}.dylib"
        ln_s formula_opt_lib(openssl)/"libcrypto.#{openssl_version}.dylib",
          racket_libdir/"libcrypto.#{openssl_version}.dylib"
      end
    end

    inreplace etc/"racket/config.rktd", prefix, opt_prefix
  end

  post_install_steps do
    run "raco", args: ["setup"], base: :bin
    inreplace "racket/config.rktd", %r{{{HOMEBREW_CELLAR}}/minimal-racket/[^/]}, "{{opt_prefix}}",
              base: :etc, audit_result: false
  end

  def caveats
    <<~EOS
      This is a minimal Racket distribution.
      If you want to build the DrRacket IDE, you may run:
        raco pkg install --auto drracket

      The full Racket distribution is available as a cask:
        brew install --cask racket
    EOS
  end

  test do
    output = shell_output("#{bin}/racket -e '(displayln \"Hello Homebrew\")'")
    assert_match "Hello Homebrew", output

    # show that the config file isn't malformed
    output = shell_output("'#{bin}/raco' pkg config")
    assert $CHILD_STATUS.success?
    assert_match Regexp.new(<<~EOS), output
      ^name:
        #{version}
      catalogs:
        https://download.racket-lang.org/releases/#{version}/catalog/
        https://download.rhombus-lang.org/releases/current/catalog/
        https://pkgs.racket-lang.org
        https://planet-compats.racket-lang.org
      default-scope:
        installation
    EOS

    # ensure Homebrew openssl is used
    if OS.mac?
      output = shell_output("DYLD_PRINT_LIBRARIES=1 #{bin}/racket -e '(require openssl)' 2>&1")
      assert_match(%r{.*#{Regexp.escape(openssl)}/.*/libssl.*\.dylib}, output)
    else
      output = shell_output("LD_DEBUG=libs #{bin}/racket -e '(require openssl)' 2>&1")
      assert_match "init: #{formula_opt_lib(openssl)}/#{shared_library("libssl")}", output
    end
  end
end
