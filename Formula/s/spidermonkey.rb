class Spidermonkey < Formula
  desc "JavaScript-C Engine"
  homepage "https://spidermonkey.dev"
  url "https://archive.mozilla.org/pub/firefox/releases/153.9.0esr/source/firefox-153.9.0esr.source.tar.xz"
  version "153.9.0"
  sha256 "ddfc6ee6a3c1ee1af70630a09e1273325dfaec3de3ee42dd56e0c5397b04fd56"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/mozilla-firefox/firefox.git", branch: "main"

  # Spidermonkey versions use the same versions as Firefox, so we simply check
  # Firefox ESR release versions.
  livecheck do
    url "https://download.mozilla.org/?product=firefox-esr-latest-ssl"
    strategy :header_match
  end

  bottle do
    manifest_sha256 "f0f6f0f7585fd265149987132def43fd6dcff05d1a61ced21f1f22df7a34ff22"
    sha256 cellar: :any, arm64_golden_gate: "dc76343c8e5f786af553b2e0e857f429a9f3fd917a01fd6c51e1850c251ef949"
    sha256 cellar: :any, arm64_tahoe:       "aaad1352f5c42178b5628b5cc77e5268d59d76dd9de432b312d2c87773269e64"
    sha256 cellar: :any, arm64_sequoia:     "40283bede7a23961d908641bb6355817545fbe033ed14e5a3f9869e7cd55bc28"
    sha256               arm64_linux:       "18ad4e7db91447140e7c287268f77df782118aed7ad2359a46b1a5405b88e25b"
    sha256               x86_64_linux:      "5d92138a3084aba8f057633699f09bf51ec569b0ce6aeb7d772322d727f3a92b"
  end

  depends_on "cbindgen" => :build
  depends_on "pkgconf" => :build
  depends_on "python@3.15" => :build
  depends_on "rust" => :build
  depends_on "icu4c@79"
  depends_on "nspr"
  depends_on "readline"

  uses_from_macos "llvm" => :build # for llvm-objdump
  uses_from_macos "m4" => :build

  on_macos do
    # Use LLD to work around lack of support for modern Apple ld
    # Issue ref: https://bugzilla.mozilla.org/show_bug.cgi?id=1844694
    depends_on "lld" => :build if DevelopmentTools.clang_build_version >= 1500
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # From python/mozbuild/mozbuild/test/configure/test_toolchain_configure.py
  fails_with :gcc do
    version "7"
    cause "Only GCC 8.1 or newer is supported"
  end

  # Apply patch used by `gjs` to bypass build error.
  # ERROR: *** The pkg-config script could not be found. Make sure it is
  # *** in your path, or set the PKG_CONFIG environment variable
  # *** to the full path to pkg-config.
  # Ref: https://discourse.gnome.org/t/gnome-45-to-depend-on-spidermonkey-115/16653
  patch do
    on_macos do
      url "https://github.com/ptomato/mozjs/commit/c82346c4e19a73ed4c7f65a6b274fc2138815ae9.patch?full_index=1"
      sha256 "0f1cd5f80b4ae46e614efa74a409133e8a69fff38220314f881383ba0adb0f87"
      type :unofficial
      resolves "https://bugzilla.mozilla.org/show_bug.cgi?id=1783570"
    end
  end

  # Apply patch used by `gjs` to work around https://bugzilla.mozilla.org/show_bug.cgi?id=1973994
  patch do
    url "https://github.com/ptomato/mozjs/commit/9aa8b4b051dd539e0fbd5e08040870b3c712a846.patch?full_index=1"
    sha256 "5c2a8c804322ccacbc37f152a4a3d48a5fc2becffb1720a41e32c03899af0be6"
    type :unofficial
    resolves "https://bugzilla.mozilla.org/show_bug.cgi?id=1973994"
  end

  deny_network_access!

  def install
    ENV.runtime_cpu_detection
    ENV.O3 if DevelopmentTools.clang_build_version >= 1500 # lld doesn't support -Os

    if OS.mac?
      inreplace "build/moz.configure/toolchain.configure" do |s|
        # Allow using brew libraries on macOS (not officially supported)
        s.sub!(/^(\s*def no_system_lib_in_sysroot\(.*\n\s*if )bootstrapped and value:/, "\\1False:")
        # Work around upstream only allowing build on limited macOS SDK (14.4 as of Spidermonkey 128)
        s.sub!(/^(\s*def mac_sdk_min_version\(.*\n\s*return )"\d+(\.\d+)*"$/, "\\1\"#{MacOS.version}\"")
      end
    end

    # https://firefox-source-docs.mozilla.org/js/build.html
    ENV["MACH_BUILD_PYTHON_NATIVE_PACKAGE_SOURCE"] = "none"
    ENV["MOZCONFIG"] = mozconfig = buildpath/"mozconfig"
    mozconfig.write <<~EOS
      # Build the JS shell and shared library
      ac_add_options --enable-project=js
      ac_add_options --enable-shared-js
      ac_add_options --prefix=#{prefix}

      # Features, optimisations, etc.
      ac_add_options --disable-bootstrap
      ac_add_options --disable-debug
      ac_add_options --disable-jemalloc
      ac_add_options --enable-hardening
      ac_add_options --enable-optimize
      ac_add_options --enable-readline
      ac_add_options --enable-release
      ac_add_options --enable-rust-simd
      ac_add_options --with-intl-api
      ac_add_options --with-system-icu
      ac_add_options --with-system-nspr
      ac_add_options --with-system-zlib
    EOS

    system "./mach", "build"
    system "./mach", "install"

    rm(lib/"libjs_static.ajs")

    js = if build.stable?
      "js#{version.major}"
    else
      bin.children(false).grep(/^js\d+$/).first
    end

    # Add an unversioned `js` to be used by dependents like `jsawk` & `plowshare`
    bin.install_symlink js => "js" unless versioned_formula?

    # Avoid writing nspr's versioned Cellar path in js*-config
    nspr_prefix = formula_opt_prefix("nspr")
    inreplace bin/"#{js}-config", nspr_prefix.realpath, nspr_prefix
  end

  test do
    path = testpath/"test.js"
    path.write "print('hello');"
    assert_equal "hello", shell_output("#{bin}/js#{version.major} #{path}").strip
    assert_equal "hello", shell_output("#{bin}/js #{path}").strip
  end
end
