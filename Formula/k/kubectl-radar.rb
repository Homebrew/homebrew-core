class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.24.1.tar.gz"
  sha256 "42f9f6b7218365f9909e1903f3724019963b914d84dbf37289b0219838a27de5"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "796cc61699a06e0adc39ef48e17734591b26d12ce75b16c00af9ac5d566f4408"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "461dd720313976dea9d0927dae5916c2259fb2f4aa8c8764b9c045d6df8ac00d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "693dd0063ea2dc7ace0ae0593f9ffb622822ed226f73103de055cd39c94438ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb1f285719a18fffed7545073d89367ac69ea4acd6945eac184d53609f6de624"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "956685f036eaa6ec230b12c2dab342e53e55ccd4cb92f025da40aa3d82dcbeea"
    sha256 cellar: :any,                 x86_64_linux:      "ad2858fd369eca6b09191872b722d3b9d0025e4b2e60edc0c4f58ee2f4e3c130"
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
