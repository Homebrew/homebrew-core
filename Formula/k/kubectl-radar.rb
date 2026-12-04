class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.23.0.tar.gz"
  sha256 "a8b95ae0845b4988631a1fc16baff3729f013f080cf0e30cae9d4126cf1d4036"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b52b361477fb22da249024490cada00f56f4ecf8e1f7d0d87506f507e6b70cc3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "586e3ce7a2aaf1c61547a9606745e5211810e6d1cc0d272ca0a4764142d626fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0afccddb90320a76fc4f73a3a504551101d20fbc040d475301785aa02c88e64d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b1ee1905a314b2047f6bf49d4d9fdb601e943195b962ff45944f305320a896c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b54e33dfaf761bddb112c45d06461c92d00b723f8c03bc112b8c3e7888baa3fc"
    sha256 cellar: :any,                 x86_64_linux:      "22c5ee8e98aea85a6c93f7fedad283edbc9bd5836d8e0aa2dcca3e0308cd51a9"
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
