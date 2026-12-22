class Ghc < Formula
  desc "Glorious Glasgow Haskell Compilation System"
  homepage "https://haskell.org/ghc/"
  license "BSD-3-Clause"
  compatibility_version 1

  stable do
    url "https://downloads.haskell.org/~ghc/9.14.1/ghc-9.14.1-src.tar.xz"
    sha256 "2a83779c9af86554a3289f2787a38d6aa83d00d136aa9f920361dd693c101e77"

    on_linux do
      on_arm do
        # TODO: try removing in 9.14.2+, https://gitlab.haskell.org/ghc/ghc/-/work_items/26994
        depends_on "binutils" => :build
      end
    end

    resource "hadrian-bootstrap-sources" do
      url "https://downloads.haskell.org/~ghc/9.14.1/hadrian-bootstrap-sources/hadrian-bootstrap-sources-9.12.2.tar.gz", using: :nounzip
      version "9.14.1"
      sha256 "dc17594bdbad3d1a2d9e88e0d8c9c07bbac2437ca879d7da6d76fd1529275f87"

      livecheck do
        formula :parent
      end
    end
  end

  livecheck do
    url "https://www.haskell.org/ghc/"
    regex(/href=.*?download[_-]ghc[_-]v?(\d+(?:[._]\d+)+)\.html/i)
    strategy :page_match do |page, regex|
      page.scan(regex).map { |match| match[0].tr("_", ".") }
    end
  end

  bottle do
    rebuild 2
    manifest_sha256 "9f1e51a388101053b6b4b4dcab87abce8419ed1717c1747e01ac1175a224cf7b"
    sha256 cellar: :any, arm64_golden_gate: "565e34ed6aaf94070fcf84defa03abf37620c607723ea3e0006c6cebe0ec0b9f"
    sha256 cellar: :any, arm64_tahoe:       "afad614e81870036199afea206de2a130b8893d06080a1bcd28195ec6133f0d9"
    sha256 cellar: :any, arm64_sequoia:     "689105ca6a343e2bab6fe1176897b89df71ade2cc7d34477cd87d0b15a55fae7"
    sha256               arm64_linux:       "8960b5ec839b7dbd686066e64419d067e8bbc89c71df58d665d9d7ffaeeae96e"
    sha256               x86_64_linux:      "a91f67625b2e2af67b1bb931b7cf7544630b086aa63ca9a4031d33c8cda80a75"
  end

  head do
    url "https://gitlab.haskell.org/ghc/ghc.git", branch: "master"

    resource "cabal-install" do
      on_macos do
        on_arm do
          url "https://downloads.haskell.org/~cabal/cabal-install-3.16.1.0/cabal-install-3.16.1.0-aarch64-darwin.tar.xz"
          sha256 "e02f4561fbce72b198a3c6c81b9f211f9c7cbf40c073f8f2ee59f835dd1dd502"
        end
        on_intel do
          url "https://downloads.haskell.org/~cabal/cabal-install-3.16.1.0/cabal-install-3.16.1.0-x86_64-darwin.tar.xz"
          sha256 "e09fec9aa6379d79a749d337446fa72f03f880a577d149c7b039592860bea095"
        end
      end
      on_linux do
        on_arm do
          url "https://downloads.haskell.org/~cabal/cabal-install-3.16.1.0/cabal-install-3.16.1.0-aarch64-linux-deb10.tar.xz"
          sha256 "88363ac9f40849adf050872c14c0891eafcba5482f73537c9f2892943d135aa7"
        end
        on_intel do
          url "https://downloads.haskell.org/~cabal/cabal-install-3.16.1.0/cabal-install-3.16.1.0-x86_64-linux-ubuntu20_04.tar.xz"
          sha256 "4396b9beb4e77e9a732aea35c3f12fa0993a64ea32d257add4b7b7d5b23c7894"
        end
      end
    end
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "python@3.15" => :build
  depends_on "sphinx-doc" => :build
  depends_on "xz" => :build
  depends_on "gmp"

  uses_from_macos "m4" => :build
  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  # A binary of ghc is needed to bootstrap ghc
  resource "binary" do
    livecheck do
      url "https://downloads.haskell.org/~ghc/#{LATEST_VERSION}/hadrian-bootstrap-sources/"
      regex(/href=.*?hadrian-bootstrap-sources[._-]v?(\d+(?:\.\d+)+)\.t/i)
    end

    on_macos do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.12.2/ghc-9.12.2-aarch64-apple-darwin.tar.xz"
        sha256 "4b61b933028c63ace950236ea3382d02e51a3d9cbd1ca3f6cf4fe14c71ff436c"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.12.2/ghc-9.12.2-x86_64-apple-darwin.tar.xz"
        sha256 "e7a40e39059dd3619d7884b7382f357e79a0f4e430181b805bdd57b3be9a7300"
      end
    end
    on_linux do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.12.2/ghc-9.12.2-aarch64-deb10-linux.tar.xz"
        sha256 "6048eae62ede069459398fa6f2e92ab9719e1b83e93a9014e6a410c54ed2755f"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.12.2/ghc-9.12.2-x86_64-ubuntu20_04-linux.tar.xz"
        sha256 "0cffff0a74131465bb5d1447400ea46080a10e3cd46d6c9559aa6f2a6a7537ac"
      end
    end
  end

  deny_network_access!

  def fetch
    return unless build.head?

    binary = buildpath/"binary"
    resource("cabal-install").stage { (binary/"bin").install "cabal" }
    resource("binary").stage do
      system "./configure", "--prefix=#{binary}",
                            "--with-gmp-includes=#{formula_opt_include("gmp")}",
                            "--with-gmp-libraries=#{formula_opt_lib("gmp")}"
      ENV.deparallelize { system "make", "install" }
    end

    cd "hadrian" do
      ENV.prepend_path "PATH", binary/"bin"
      system "cabal", "v2-update"
      system "cabal", "v2-install", "--only-download", *std_cabal_v2_args
      system "cabal", "v2-install", "alex", "happy", "--only-download", *std_cabal_v2_args
    end
  end

  def install
    # ENV.cc and ENV.cxx return specific compiler versions on Ubuntu, e.g.
    # gcc-11 and g++-11 on Ubuntu 22.04. Using such values effectively causes
    # the bottle (binary package) to only run on systems where gcc-11 and g++-11
    # binaries are available. This breaks on many systems including Arch Linux,
    # Fedora and Ubuntu 24.04, as they provide g** but not g**-11 specifically.
    #
    # The workaround here is to hard-code both CC and CXX on Linux.
    ENV["CC"] = ENV["ac_cv_path_CC"] = OS.linux? ? "cc" : ENV.cc
    ENV["CXX"] = ENV["ac_cv_path_CXX"] = OS.linux? ? "c++" : ENV.cxx
    ENV["LD"] = ENV["MergeObjsCmd"] = "ld"
    ENV["PYTHON"] = python3

    binary = buildpath/"binary"
    ENV.prepend_path "PATH", binary/"bin"
    args = %W[
      --with-gmp-includes=#{formula_opt_include("gmp")}
      --with-gmp-libraries=#{formula_opt_lib("gmp")}
    ]
    hadrian = if build.head?
      cd "hadrian" do
        # Run inside Hadrian directory to use the same fixed index-state as upstream CI
        system "cabal", "v2-install", "alex", "happy", *std_cabal_v2_args(installdir: binary/"bin")
      end
      system "./boot"
      "hadrian/build"
    else
      resource("binary").stage do
        system "./configure", "--prefix=#{binary}", *args
        ENV.deparallelize { system "make", "install" }
      end
      system "hadrian/bootstrap/bootstrap.py", "-s", resource("hadrian-bootstrap-sources").cached_download
      "_build/bin/hadrian"
    end

    if OS.mac?
      # https://gitlab.haskell.org/ghc/ghc/-/issues/22595#note_468423
      args << "--with-ffi-libraries=#{MacOS.sdk_path}/usr/lib"
      args << "--with-ffi-includes=#{MacOS.sdk_path}/usr/include/ffi"
    end

    system "./configure", "--prefix=#{prefix}", "--disable-numa", "--with-system-libffi", *args
    # Skip profiled libraries: they are over half of the installed size and only used to profile Haskell programs
    hadrian_args = %W[
      -j#{ENV.make_jobs}
      --prefix=#{prefix}
      --flavour=release+no_profiled_libs
      --docs=no-haddocks
      --docs=no-sphinx-html
      --docs=no-sphinx-pdfs
    ]
    # Build PIC so static libraries can be used to build PIE in dependents. This is the default on ARM:
    # https://gitlab.haskell.org/ghc/ghc/-/blob/ghc-9.14.1-release/compiler/GHC/Driver/DynFlags.hs#L1275-1300
    hadrian_args << "*.*.ghc.*.opts += -fPIC -fexternal-dynamic-refs" if OS.linux? && !Hardware::CPU.arm?

    # Let hadrian handle its own parallelization
    ENV.deparallelize { system hadrian, "install", *hadrian_args }

    bash_completion.install "utils/completion/ghc.bash" => "ghc"
    ghc_libdir = if build.head?
      lib.glob("ghc-*").first
    else
      lib/"ghc-#{version}"
    end
    (ghc_libdir/"lib/package.conf.d/package.cache").unlink
    (ghc_libdir/"lib/package.conf.d/package.cache.lock").unlink
  end

  post_install_steps do
    run "ghc-pkg", args: ["recache"], base: :bin
  end

  test do
    (testpath/"hello.hs").write('main = putStrLn "Hello Homebrew"')
    assert_match "Hello Homebrew", shell_output("#{bin}/runghc hello.hs")
  end
end
