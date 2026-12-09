class AwsLc < Formula
  desc "General-purpose cryptographic library"
  homepage "https://github.com/aws/aws-lc"
  url "https://github.com/aws/aws-lc/archive/refs/tags/v5.16.0.tar.gz"
  sha256 "6afc782dc7434ec3fff20d4d725e8980fdadb028924f3bc5771874d823eb54bb"
  license all_of: ["Apache-2.0", "ISC", "OpenSSL", "MIT", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e5cc4ea6e62070a427c20b1767e0001b9061ca20f7f07c359736c61d729d47f0"
    sha256 cellar: :any, arm64_golden_gate: "b6bd701b8a82231c3158efbae1838fb02531fcdf5d0da9b702cf8b39c2238cb3"
    sha256 cellar: :any, arm64_tahoe:       "50e463f1d01057f356e70cf3bf1fe403d26a11fb89ffabd2308616f09127042a"
    sha256 cellar: :any, arm64_sequoia:     "0f7a096faab5178d4d6aa775564fdb47d265a51e04b7647287f38c66864934bd"
    sha256 cellar: :any, arm64_linux:       "f9e45b63b87465c588d78b34a5fd88e9a2acd2aaa9465cb8b49e60371bedd404"
    sha256 cellar: :any, x86_64_linux:      "d3909e6763e2c9f9bc049c62f9f33b2b02df07f65373f44174c4bab862099d7e"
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
