class KubectlRadar < Formula
  desc "Missing open-source Kubernetes UI with a built-in MCP server for AI agents"
  homepage "https://radarhq.io"
  url "https://github.com/skyhook-io/radar/archive/refs/tags/v1.24.0.tar.gz"
  sha256 "790c4f3e92d9808e7bf8af3cd60a58cef855810ab18d455d7ba913bfd0cc59ce"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "eee5bed3f1a86e864ec4d29f81b8e2f487ab95a845584baebf54b241dd89a5a2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb20505249dc7e168a1a09302bbd94b67e75a557bd5f0f747f591659963e92d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b7c2b365722c617b3ad3bfacd5bd78aeef12dddeacbde2c947389d3c0b72b7f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5825cd1fd1ec956d997aec8d367d148d4616a1590591d9ec295dc9fb324cddd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cca6573ff9128e5ee62ec990d81d92d6f050dfff7ac64d0426af6123753494eb"
    sha256 cellar: :any,                 x86_64_linux:      "4ca04a4fea70674e5121888b66376d4ef219e4598016d913d5ac7e03179a415d"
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
