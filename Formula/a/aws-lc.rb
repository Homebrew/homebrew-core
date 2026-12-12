class AwsLc < Formula
  desc "General-purpose cryptographic library"
  homepage "https://github.com/aws/aws-lc"
  url "https://github.com/aws/aws-lc/archive/refs/tags/v5.17.0.tar.gz"
  sha256 "c3b70500ed9e693ee9174bf5eb6a0c56210ceed7389dd4b72d0ad1a707836ff5"
  license all_of: ["Apache-2.0", "ISC", "OpenSSL", "MIT", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d68256608f568f42bde9d45f67694fb42ac8f5f0f5e967d6761eb10c96b6cca5"
    sha256 cellar: :any, arm64_golden_gate: "10db8d0eeaf80d61dd98b2dea41f09f82a504c64ffeb74336764c64243624bd9"
    sha256 cellar: :any, arm64_tahoe:       "92db6db2932942ce828e3070440f3aa43609cc1a359108d219e4b810262cf2db"
    sha256 cellar: :any, arm64_sequoia:     "f133312e88e8cbf52f9eea42b46b5f1a726372cfaed990798a7d2e791224b260"
    sha256 cellar: :any, arm64_linux:       "9d19bf7549463726c2daecef39d2378bd825a8f23055976d770af42e5fa8481d"
    sha256 cellar: :any, x86_64_linux:      "8ba4d22030282cebf924b0cb7ad58088887e43abd370337cb3b56ea29c420645"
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
