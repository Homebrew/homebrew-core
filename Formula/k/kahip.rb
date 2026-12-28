class Kahip < Formula
  desc "Karlsruhe High Quality Partitioning"
  homepage "https://algo2.iti.kit.edu/documents/kahip/index.html"
  url "https://github.com/KaHIP/KaHIP/archive/refs/tags/v3.33.tar.gz"
  sha256 "c8879c15719022d5963ffa2fdc32d13ef1cffd31a3c8a1b0cefc1010a80732e4"
  license "MIT"
  head "https://github.com/KaHIP/KaHIP.git", branch: "master"

  bottle do
    manifest_sha256 "d856adea622196458e14e8986beb044ce20e47e07549894be2b0e44d647a401d"
    sha256 cellar: :any, arm64_golden_gate: "ad4c59215aee1cc86e58020877558fc58a6ff90c603dbe4c45e7876d19f79323"
    sha256 cellar: :any, arm64_tahoe:       "07a2ed0d6f1d90f51172c9b9db84345347edc03854a72bc3198b134aaba002a4"
    sha256 cellar: :any, arm64_sequoia:     "e70b173c9d2ae9a3d3eb660f95a4b20b7e05366a3fc20a12719203a809032629"
    sha256 cellar: :any, arm64_linux:       "3ebb424c848ac0cd936e84dcb9d59b5a42133af54c3435d4e88e35e1b70cb9d8"
    sha256 cellar: :any, x86_64_linux:      "35944b45ed6a9b74d2d7c15e0b8b74c2d0d58fca2e09f41ff16a5a6ccb124ab0"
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
