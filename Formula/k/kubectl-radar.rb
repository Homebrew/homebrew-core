class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.25.1.tar.gz"
  sha256 "3bf0ff92f5d0c65e0c76c58b2524059947e37987e960eaabaf19c917e9c43029"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5c62010496f45d94bcf67b73ca4fbc0816e40d0655435ce539e9d282dd61dd6e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72cf46aef85ab65f1f54b5912916b9bbbb1eaf950c4f206cf14f74a8e02936cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43e6340ae1fc8f0778d2e6052baa9f8a9e14dd130e1c772aee539a4bb4fc4f55"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2199982adbbfa0840c7e0914ad27de50f2304e1bafed6585a4e2f78affbdd5a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "05249bf08079bb73fa1dc711549e884e3776ea8caebecd0035f0c6337f45b259"
    sha256 cellar: :any,                 x86_64_linux:      "1e0284bb902f4f101a04591c01cea05f39c1144ad6f935ca363a790d91dc28a2"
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
