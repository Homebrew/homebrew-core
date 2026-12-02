class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.22.2.tar.gz"
  sha256 "15e47d07b6c8f41b6cd71755f1770cd761ec80547aa771ce54b2c2243c4e068f"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f36fa2cf666e11962b454419e5209ed65a962be2965f3ccffd7a2f5aebd86023"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b23d48ca38082a3255abda07fde87e211c840d167e9a2d2ff0038acdbe100336"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "80fec1e06a8a5c483a9284989759c77961ee215117f2953e625cd49da953ccc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "445d52e81a3d194d7ce4cfabfc0bd25e266f54790e61095d8fc9acf3b2a1f430"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "69ff64cade1c9b46d5a75f1e1547edc311c223fd43eaae09369fdaa2c2ad0ef4"
    sha256 cellar: :any,                 x86_64_linux:      "4ae03e56f62d16eb7ce8a5a96db500bef32d8f63f473fd9f767824d340dabae6"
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
