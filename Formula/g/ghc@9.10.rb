class GhcAT910 < Formula
  desc "Glorious Glasgow Haskell Compilation System"
  homepage "https://haskell.org/ghc/"
  url "https://downloads.haskell.org/~ghc/9.10.3/ghc-9.10.3-src.tar.xz"
  sha256 "d266864b9e0b7b741abe8c9d6a790d7c01c21cf43a1419839119255878ebc59a"
  # We build bundled copies of libffi and GMP so GHC inherits the licenses
  license all_of: [
    "BSD-3-Clause",
    "MIT", # libffi
    any_of: ["LGPL-3.0-or-later", "GPL-2.0-or-later"], # GMP
  ]
  compatibility_version 1

  livecheck do
    url "https://gitlab.haskell.org/ghc/ghc/-/wikis/GHC%20Status#all-released-ghc-versions"
    regex(/v?(9\.10(?:\.\d+)+)[._-]notes/i)
  end

  bottle do
    rebuild 4
    manifest_sha256 "d00c8872ff361e27bdddb6c5c528335bdac839706ffdff3e106933ebf8ff53f8"
    sha256 cellar: :any, arm64_golden_gate: "26636555cc528ae268f74cd351b9924c2f98835d6eb1380f2be03946cdb72a0a"
    sha256 cellar: :any, arm64_tahoe:       "61b4523d731e4e509a41cdeb4d3a4200adeb541b65d7dd7ca12b3b7ab4ae1320"
    sha256 cellar: :any, arm64_sequoia:     "215def5d4bbfb4acf2ad48124b4352fdb55f441d9656ae4d4adc69ecb15ec86d"
    sha256 cellar: :any, arm64_linux:       "0fecd304531e00292ef60b6642b54686364427b6d2887de3ef210c4f61f6ef61"
    sha256 cellar: :any, x86_64_linux:      "ccc41231eaee72d6e32203b07e08cac00acd9d62997e098d56545cd0a81a86bf"
  end

  keg_only :versioned_formula

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "python@3.15" => :build
  depends_on "sphinx-doc" => :build
  depends_on "xz" => :build

  uses_from_macos "m4" => :build
  uses_from_macos "ncurses"

  on_linux do
    depends_on "gmp" => :build
  end

  # A binary of ghc is needed to bootstrap ghc
  resource "binary" do
    livecheck do
      url "https://downloads.haskell.org/~ghc/#{LATEST_VERSION}/hadrian-bootstrap-sources/"
      regex(/href=.*?hadrian-bootstrap-sources[._-]v?(\d+(?:\.\d+)+)\.t/i)
    end

    on_macos do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.8.1/ghc-9.8.1-aarch64-apple-darwin.tar.xz"
        sha256 "a38bb06f60c92d348e3ee927a4a88e88488f874e99f440d06244a4e4f9db9e3b"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.8.1/ghc-9.8.1-x86_64-apple-darwin.tar.xz"
        sha256 "1ea10e3b4b81b4159737128434babefff891b68345e48516828547ad8949820e"
      end
    end
    on_linux do
      on_arm do
        url "https://downloads.haskell.org/~ghc/9.8.1/ghc-9.8.1-aarch64-deb10-linux.tar.xz"
        sha256 "aab7af72614f8bf9ca624407aa4dbc69bc009c2b4cc1a0f3c062008db81bdb95"
      end
      on_intel do
        url "https://downloads.haskell.org/~ghc/9.8.1/ghc-9.8.1-x86_64-ubuntu20_04-linux.tar.xz"
        sha256 "436a34dffafdd0fe2019e973805d479b6a0494f7bd1200502efa95a3c73053b1"
      end
    end
  end

  resource "hadrian-bootstrap-sources" do
    url "https://downloads.haskell.org/~ghc/9.10.3/hadrian-bootstrap-sources/hadrian-bootstrap-sources-9.8.1.tar.gz", using: :nounzip
    version "9.10.3"
    sha256 "eec7233763bc31801fcbc996edc9c1f5abae707c1661deb8b22f0a7c2780b5e9"

    livecheck do
      formula :parent
    end
  end

  # Remove RTS `-undefined dynamic_lookup` use broken by macOS 26 linkers, from 9.10.4 backports (GHC MR !16079)
  # TODO: Try removing in 9.10.4
  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/6db1e81c76b338ca18677906c9767e5f60e9ff0e.diff"
    sha256 "48f8a2bdb6af1c060f6f4d976744c9d9d1c3297c9f8f26ca39f65a18dab7f81c"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/d0966d3753da095dc76f2c314b2eb0dcbc828b65.diff"
    sha256 "229cf8ebf7c3228a4addf1c6dc40d79b1d4892fad4e9ca339dfc393fbc1cac2e"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/4ab3132f1318f36b84e7a9382bb7f26144e22388.diff"
    sha256 "cbe091d1c20473b6e1eb7e0a86674f09a336cd2fffb094656d19bd3b21aea6f4"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/31db96c597a6427c49de52def42883e7a3352569.diff"
    sha256 "cb5e5e7028891293927a2e2daa730dee33bfa0458f2d386cb724d0f55b22e187"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/2c27a1e1a39b45816323b9b0cda8585599625b63.diff"
    sha256 "399415d688a941ffcd5d22027cb3529ca2808ad9ced5e7b9a1ab9605f6bcfbe2"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/e1911282f61806b41fe78024b784b2d4daf4a1f8.diff"
    sha256 "60a363e1edcdf4242a8e1113b53f9545a118aa10a465c0513abfa09faa58a398"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
  end

  patch do
    url "https://gitlab.haskell.org/ghc/ghc/-/commit/062c10a7cb68ee95ff52ae76552d6c4ff01b1d66.diff"
    sha256 "a28682b246f66900d450c877ede7b44f31b11d1a619ed692fb0ed99fea291642"
    type :backport
    resolves "https://gitlab.haskell.org/ghc/ghc/-/issues/26166"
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

    # macOS `patch` ignores the git renames in the backported diffs, so finish moving these files
    # TODO: Try removing in 9.10.4
    %w[atomic bitrev bswap clz ctz longlong mulIntMayOflo pdep popcnt word2float].each do |file|
      mv "libraries/ghc-prim/cbits/#{file}.c", "rts/prim" unless File.exist?("rts/prim/#{file}.c")
    end

    binary = buildpath/"binary"
    resource("binary").stage do
      binary_args = []
      if OS.linux?
        binary_args << "--with-gmp-includes=#{formula_opt_include("gmp")}"
        binary_args << "--with-gmp-libraries=#{formula_opt_lib("gmp")}"
      end

      system "./configure", "--prefix=#{binary}", *binary_args
      ENV.deparallelize { system "make", "install" }
    end

    ENV.prepend_path "PATH", binary/"bin"
    system "hadrian/bootstrap/bootstrap.py", "-s", resource("hadrian-bootstrap-sources").cached_download

    args = []
    if OS.mac?
      # https://gitlab.haskell.org/ghc/ghc/-/issues/22595#note_468423
      args << "--with-ffi-libraries=#{MacOS.sdk_path}/usr/lib"
      args << "--with-ffi-includes=#{MacOS.sdk_path}/usr/include/ffi"
      args << "--with-system-libffi"
    end

    system "./configure", "--prefix=#{prefix}", "--disable-numa", "--with-intree-gmp", *args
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
