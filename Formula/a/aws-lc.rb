class AwsLc < Formula
  desc "General-purpose cryptographic library"
  homepage "https://github.com/aws/aws-lc"
  url "https://github.com/aws/aws-lc/archive/refs/tags/v5.18.0.tar.gz"
  sha256 "f42816a0882ad20bf6d510d5fbafc5976840aa1e6127736d2907ee41b0d06f13"
  license all_of: ["Apache-2.0", "ISC", "OpenSSL", "MIT", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4b54dfcc8d2e4d1307d691044a777993adf8ef8372b90d2a02b87208a967874d"
    sha256 cellar: :any, arm64_golden_gate: "cd5a11ce3a7d492cd3ac60d90481e693a7d67b441f1295752a2f7c6506a1a9cf"
    sha256 cellar: :any, arm64_tahoe:       "03073bc8e8b8d8348d353c5586e1fab8895e465355917e479ccb0c2c9a59536f"
    sha256 cellar: :any, arm64_sequoia:     "124edc089f5a9312e8cc092679e964f060451a48982aebba92d45bbe2f5402e5"
    sha256 cellar: :any, arm64_linux:       "d53e1fe03f0c2af276c48cab85c9b5c1f1151bc111eadc045fc0c5fc22782cfa"
    sha256 cellar: :any, x86_64_linux:      "43938f897b3f5f8ed8ca24bf18e60582fb31e116aa5d3a6d24efd50ad05d129d"
  end

  depends_on "bindgen" => :build
  depends_on "cmake" => :build
  depends_on "go" => :build

  uses_from_macos "llvm" => :build # for libclang
  uses_from_macos "perl" => :build

  on_macos do
    keg_only "it conflicts with OpenSSL"
  end

  deny_network_access!

  def install
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DGENERATE_RUST_BINDINGS=ON
    ]
    # Build with ENABLE_DIST_PKG to avoid conflicting with OpenSSL symbols and files,
    # https://github.com/aws/aws-lc/blob/main/BUILDING.md#distribution-packaging-mode
    args << "-DENABLE_DIST_PKG=ON" if OS.linux?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args

    # The jitter entropy collector must be built without optimisations
    ENV.O0 { system "cmake", "--build", "build", "--target", "jitterentropy" }

    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"testfile.txt").write("This is a test file")
    expected_checksum = "e2d0fe1585a63ec6009c8016ff8dda8b17719a637405a4e23c0ff81339148249"
    bssl = OS.mac? ? "bssl" : "aws-lc-bssl"
    output = shell_output("#{bin}/#{bssl} sha256sum testfile.txt")
    assert_match expected_checksum, output
  end
end
