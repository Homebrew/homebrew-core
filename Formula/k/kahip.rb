class Kahip < Formula
  desc "Karlsruhe High Quality Partitioning"
  homepage "https://algo2.iti.kit.edu/documents/kahip/index.html"
  url "https://github.com/KaHIP/KaHIP/archive/refs/tags/v3.31.tar.gz"
  sha256 "d180626029d8c5f3a9fe55e59d7cfc197b8e2fbc61bf666ae8268d0ae019a11f"
  license "MIT"
  head "https://github.com/KaHIP/KaHIP.git", branch: "master"

  bottle do
    manifest_sha256 "6a18908a4c307f3c43a8fe33f9a3b4a3e93ea21d8d379cf14cf182601761d547"
    sha256 cellar: :any, arm64_golden_gate: "9d3b71545a077577b121e3b6a00a3fab6e71d06cd2c2cf4256226078a9a5364f"
    sha256 cellar: :any, arm64_tahoe:       "ed76367c3d41b746ee2743729aa3eca49421699f54080eb075d3586abfbcbb4e"
    sha256 cellar: :any, arm64_sequoia:     "a20f1954bd527b24cab617b0e571c5fb510060ae9c08e7340fd40c9c4ab1f4e0"
    sha256 cellar: :any, arm64_linux:       "fa7d96bc9d76087dcef0c39e5c9a47db353c58e46c4dd7df89f2b0c57a7ad33d"
    sha256 cellar: :any, x86_64_linux:      "12735c91fbe70c75214ea9023f9e3ad64fee663c1092063d46d6904c0513f95a"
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
