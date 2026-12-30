class Unshield < Formula
  desc "Extract files from InstallShield cabinet files"
  homepage "https://github.com/twogood/unshield"
  url "https://github.com/twogood/unshield/archive/refs/tags/1.8.0.tar.gz"
  sha256 "09de2a5ce990ea3df2f654e40c01420d043a5fab1c41abda0098d238b244c22b"
  license "MIT"
  head "https://github.com/twogood/unshield.git", branch: "main"

  bottle do
    manifest_sha256 "4ae853a118c75b0b241c11be453ee29f73478c20fa63ae7e71022856b3a3877b"
    sha256 cellar: :any, arm64_golden_gate: "e099107956623edb5433d569eca300e3e71bd78967744b4282b328d3e90eaf8b"
    sha256 cellar: :any, arm64_tahoe:       "28b0348ae06f3917a67055fef8c3488536892823ebe63ba134354311ec0d5a8e"
    sha256 cellar: :any, arm64_sequoia:     "c34a0300f58fb55458eda25f3d61f928dc3c88dde6976c6684652a26cc65f8b0"
    sha256 cellar: :any, arm64_linux:       "dd9ea1d8c176da6f3c4c7483e4c1cf5885ca685b5dd2654c8a3043ea1a7dbea1"
    sha256 cellar: :any, x86_64_linux:      "da956551623a1cabf9e801ee4e2bed7acc4cce63a8396dd6fcc741cd5f18b72b"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # cmake check for libiconv will miss the OS library without this hint
    ENV.append "LDFLAGS", "-liconv" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-DUSE_OUR_OWN_MD5=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"unshield", "-e", "sjis", "-V"
  end
end
