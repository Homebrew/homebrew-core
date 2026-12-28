class AwsLc < Formula
  desc "General-purpose cryptographic library"
  homepage "https://github.com/aws/aws-lc"
  url "https://github.com/aws/aws-lc/archive/refs/tags/v5.19.0.tar.gz"
  sha256 "c11806b5b53c781916d31e1e966ba68ee76d5c3ec30e0b11fab25702736a2929"
  license all_of: ["Apache-2.0", "ISC", "OpenSSL", "MIT", "BSD-3-Clause"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3adb5d0f1e2f65a2655237213ce5b4570e6b1cdd3be0373c03af9841644da3ae"
    sha256 cellar: :any, arm64_golden_gate: "8200b05cf6a1c9f027a984fdd49f6c41f3ce21f72843fcde115e17aad718b0bf"
    sha256 cellar: :any, arm64_tahoe:       "515793d5a6172987137ab3a58cbe18293493e46133ffaad0e827a3a9367f6603"
    sha256 cellar: :any, arm64_sequoia:     "285e9f33c8f2db9048e2802f653edb3747749dcd8635fea2acb15e5d8c40ea3e"
    sha256 cellar: :any, arm64_linux:       "e25ee28c6857758284a33abf8a68d7eb870ea16b0ea5c47619651f07bb2a5503"
    sha256 cellar: :any, x86_64_linux:      "28e8f35d937957007c943d008e686388f5ab5caa28a8e696221b8db25040f327"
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
