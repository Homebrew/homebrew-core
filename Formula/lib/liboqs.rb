class Liboqs < Formula
  desc "Library for quantum-safe cryptography"
  homepage "https://openquantumsafe.org/"
  url "https://github.com/open-quantum-safe/liboqs/archive/refs/tags/0.17.0.tar.gz"
  sha256 "1f80061524a1db057e18197492cb5dc7aeea6210d24050fb314e2c94c22e11e7"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f137cc5360367029d862143ce63ccf17e5228430ea338e85731ba12b53d8fddc"
    sha256 cellar: :any, arm64_golden_gate: "b8904ece58374fb950c491f9b4c9c6263411dd32e66cc2d7df939935bbdbf094"
    sha256 cellar: :any, arm64_tahoe:       "6ae630cb7da471cd1a95159ac7025daf09c898d998aa71b37e41c8727ee6b069"
    sha256 cellar: :any, arm64_sequoia:     "6ca8fa575694887da9bc91e8e9f8a681eba20721330b8b3d2ec8dceafeb7ca2b"
    sha256 cellar: :any, arm64_linux:       "15cf3da6ada7b3908afb21f7fd99e5927d74cbc1c2742295002097fdac4f9a59"
    sha256 cellar: :any, x86_64_linux:      "d58df22c38a6f27b5380e2b2e6705ad6ea26c03e223caad67a206bfd469b0e3b"
  end

  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "ninja" => :build
  depends_on "openssl@4"

  deny_network_access!

  def openssl = "openssl@4"

  def install
    # Preserve per-target `-march` flags for code selected by runtime CPU detection (`OQS_DIST_BUILD`)
    ENV.runtime_cpu_detection

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DOQS_USE_OPENSSL=ON
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix(openssl)}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "tests"
  end

  test do
    cp pkgshare/"tests/example_kem.c", "test.c"
    system ENV.cc, "test.c",
                  "-I#{formula_opt_include(openssl)}", "-I#{include}",
                  "-L#{formula_opt_lib(openssl)}", "-L#{lib}",
                  "-loqs", "-lssl", "-lcrypto", "-o", "test"
    assert_match "operations completed", shell_output("./test")
  end
end
