class Kahip < Formula
  desc "Karlsruhe High Quality Partitioning"
  homepage "https://algo2.iti.kit.edu/documents/kahip/index.html"
  url "https://github.com/KaHIP/KaHIP/archive/refs/tags/v3.32.tar.gz"
  sha256 "94926d2de179ddbb403754dc44da16196c28691a80ecf253401202d0ff5740be"
  license "MIT"
  head "https://github.com/KaHIP/KaHIP.git", branch: "master"

  bottle do
    manifest_sha256 "ee2cb0203de3a5de4f981b51878ed5dcd1b5f6e468107c01123ea5a845554d3e"
    sha256 cellar: :any, arm64_golden_gate: "bde589f9834aebe6765fd05deceeb947c719fa411271772b4838d5721772b8f8"
    sha256 cellar: :any, arm64_tahoe:       "bf0d327f09311bea6d651b7f3d616d89fe80fcc8e3c733493b2f7402953a607a"
    sha256 cellar: :any, arm64_sequoia:     "47c650b35a2f5725269a91e691df3f088c88ba2a097eac78730308df258f5526"
    sha256 cellar: :any, arm64_linux:       "0a57ba6945169356d6740e6b71f42e2f05c4aa6c600ac7d89b4b8a68064f3f33"
    sha256 cellar: :any, x86_64_linux:      "99149a3d685f2c5b67ec39969ccf0ada386f886ad024635ca25fdf0029abf3ea"
  end

  depends_on "cmake" => :build
  depends_on "open-mpi"

  on_macos do
    depends_on "libomp"
  end

  conflicts_with "mcp-toolbox", because: "both install `toolbox` binaries"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{bin}/interface_test")
    assert_match "edge cut 2", output
  end
end
