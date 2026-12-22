class GhcAT912 < Formula
  desc "Glorious Glasgow Haskell Compilation System"
  homepage "https://haskell.org/ghc/"
  url "https://downloads.haskell.org/~ghc/9.12.5/ghc-9.12.5-src.tar.xz"
  sha256 "22862dae9706c1383a4a91a5c1e2e2b00deadea61faaeb84cd199b43177ecc5b"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://www.haskell.org/ghc/"
    regex(/href=.*?download[_-]ghc[_-]v?(9[._]12[._]\d+)\.html/i)
    strategy :page_match do |page, regex|
      page.scan(regex).map { |match| match[0].tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "7fa8f78c836397cb1e643737b19501466d4327cc3f96354b1f0a87a3ebbad911"
    sha256 cellar: :any, arm64_golden_gate: "5816e5ce27919e89f0a8be87b251b77ab9379ce49f720d209d4b224086748eb1"
    sha256 cellar: :any, arm64_tahoe:       "8648b9f53187543191302f60f8eeb7eaa5d3dd5d550e5fbd32038739c725a475"
    sha256 cellar: :any, arm64_sequoia:     "29fd27a65ba2dda94327b239ba0f0ac5be37827f53f2fafccb18e99b6d4f98ad"
    sha256               arm64_linux:       "ad441ad538d68b1883a13703fbc1488ef12f12319fc021a2a5e5c16c1af1a8f6"
    sha256               x86_64_linux:      "bfe04b8f641d54456060050cd79484b85516a4a27cf8a8d97e2a3d2dbf618bc0"
  end

  keg_only :versioned_formula

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "python@3.15" => :build
  depends_on "sphinx-doc" => :build
  depends_on "xz" => :build
  depends_on "gmp"

  uses_from_macos "m4" => :build
  uses_from_macos "libffi"
  uses_from_macos "ncurses"

  on_linux do
    on_arm do
      # https://gitlab.haskell.org/ghc/ghc/-/work_items/26994
      depends_on "binutils" => :build
    end
  end

  # A binary of ghc is needed to bootstrap ghc
  resource "binary" do
    livecheck do
      url "https://downloads.haskell.org/~ghc/#{LATEST_VERSION}/hadrian-bootstrap-sources/"
      regex(/href=.*?hadrian-bootstrap-sources[._-]v?(\d+(?:\.\d+)+)\.t/i)
    end

    on_macos do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.10.1/ghc-9.10.1-aarch64-apple-darwin.tar.xz"
        sha256 "ffaf83b5d7a8b2c04920c6e3909c0be21dde27baf380d095fa27e840a3a2e804"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.10.1/ghc-9.10.1-x86_64-apple-darwin.tar.xz"
        sha256 "8cf22188930e10d7ac5270d425e21a3dab606af73a655493639345200c650be9"
      end
    end
    on_linux do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.10.1/ghc-9.10.1-aarch64-deb10-linux.tar.xz"
        sha256 "e6df50e62b696e3a8b759670fc79207ccc26e88a79a047561ca1ccb8846157dd"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.10.1/ghc-9.10.1-x86_64-ubuntu20_04-linux.tar.xz"
        sha256 "ae3be406fdb73bd2b0c22baada77a8ff2f8cde6220dd591dc24541cfe9d895eb"
      end
    end
  end

  resource "hadrian-bootstrap-sources" do
    url "https://downloads.haskell.org/~ghc/9.12.5/hadrian-bootstrap-sources/hadrian-bootstrap-sources-9.10.1.tar.gz", using: :nounzip
    version "9.12.5"
    sha256 "78a71037a3a33bcb0ea741a18a3205b1d18bc5e44edbf4a6b726b4fffc1d61c0"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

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
    args = %W[
      --with-gmp-includes=#{formula_opt_include("gmp")}
      --with-gmp-libraries=#{formula_opt_lib("gmp")}
    ]
    resource("binary").stage do
      system "./configure", "--prefix=#{binary}", *args
      ENV.deparallelize { system "make", "install" }
    end

    ENV.prepend_path "PATH", binary/"bin"
    system "hadrian/bootstrap/bootstrap.py", "-s", resource("hadrian-bootstrap-sources").cached_download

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
    # https://gitlab.haskell.org/ghc/ghc/-/blob/ghc-9.12.4-release/compiler/GHC/Driver/DynFlags.hs#L1298-1322
    hadrian_args << "*.*.ghc.*.opts += -fPIC -fexternal-dynamic-refs" if OS.linux? && !Hardware::CPU.arm?

    # Let hadrian handle its own parallelization
    ENV.deparallelize { system "_build/bin/hadrian", "install", *hadrian_args }

    bash_completion.install "utils/completion/ghc.bash" => "ghc"
    (lib/"ghc-#{version}/lib/package.conf.d/package.cache").unlink
    (lib/"ghc-#{version}/lib/package.conf.d/package.cache.lock").unlink
  end

  post_install_steps do
    run "ghc-pkg", args: ["recache"], base: :bin
  end

  test do
    (testpath/"hello.hs").write('main = putStrLn "Hello Homebrew"')
    assert_match "Hello Homebrew", shell_output("#{bin}/runghc hello.hs")
  end
end
