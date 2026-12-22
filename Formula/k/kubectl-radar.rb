class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.24.2.tar.gz"
  sha256 "1331565d08243c920d7a3c40306ae4439fef1fd841bc9deeeee33a0bdd3d519a"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "02d78776603646881b1c9dea00b5967f1145bbe9c9acb3d8b63c59e55780e793"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee70b52177c40c84bb35f31780b927c7f19c0faa76e38ec7c131c119675a4bb9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "114db750f4c1cf170bc707037a8410fff84fb3c6a94d5ef9b5d2083628281f8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5fa1a5d432f2e4620b20e27b42365f8f8420925473c2d8084865d6ec31b7de1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0c95515c6f304a1fed73e8907d6b6f8816a9965992ce31ab25217a60e25718a3"
    sha256 cellar: :any,                 x86_64_linux:      "811e02a84253667c5b22d12bf9d228e7662c6ca18c01e7dda030f97ae3bf188f"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "npm", "ci", *std_npm_args(prefix: false)
    system "go", "mod", "download"
  end

  def install
    system "make", "build", "-j1", "VERSION=#{version}"
    bin.install "radar" => "kubectl-radar"
    bin.install_symlink "kubectl-radar" => "radar"
  end

  test do
    assert_equal "radar #{version}", shell_output("#{bin}/kubectl-radar -version").chomp
    assert_match "failed to initialize K8s client",
      shell_output("#{bin}/kubectl-radar 2>&1", 1)
  end
end
