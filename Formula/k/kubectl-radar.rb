class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.25.0.tar.gz"
  sha256 "1769db179ac595604b1db50a54a3015a9b5f28acafaea2ec52e743ceaaf26647"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f2f9a96f54a5ea96d9f0c6563b760621bf65b934ce8ba6248654060bf33057eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da90a78a799602f1095b6d77a7ed4b1968a1ea74b0c7fdda65be53b5b40b841c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8d3c5efd42d1c0c68645216b7dfabf8645ef25577ee0427053a3372561d086e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "331bfe3387d57b6af95bd41f0b30d553918236cbd00a0226cce52e61a3e09edc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f9e9ce4cf20ddfe28a3ec685f2970d9233f9bd90699d77587bf6e3bcb004495d"
    sha256 cellar: :any,                 x86_64_linux:      "a4114036f169d130ac72c74c9cef83a4b06432464221b34aad18a2d864e367f4"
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
