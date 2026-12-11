class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.23.1.tar.gz"
  sha256 "cd87b8886b8fe41b708bfee9ff38def5d7cf694b61c2e5f5c44c0bc354747d39"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8664cf4b7c478d69ca836132fc450f01ab9dfdc7209e04848e739e90a685448f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6c96210d912bdeeaed43c6f5c85f74147a3e217415c9d3a8b4b7d252018d909e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d15b74fb6ec3ea9909c98a546fd54865c0910cce7f5627220efae72f5b233215"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5fc4257528e93017978eedc3bf733411d85082e5038e445d93233cfc42c8073"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "411b10e0c382b7435c4af6f7eb19f29ec773a2848c850a07fb087106694bed61"
    sha256 cellar: :any,                 x86_64_linux:      "488df33e11e5b31d0a8ff68c29933044547046bf847f86bf6606d7137e883e0d"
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
