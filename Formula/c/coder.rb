class Coder < Formula
  desc "Tool for provisioning self-hosted development environments with Terraform"
  homepage "https://coder.com"
  url "https://github.com/coder/coder/archive/refs/tags/v2.39.6.tar.gz"
  sha256 "efb0e3fee509bf3cb719c5f1d4530462bafee834315f19cc6b85205e7f5ceeaf"
  license "AGPL-3.0-only"
  head "https://github.com/coder/coder.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "16c3fda7ffa15ec919aa379d7391265a63463b3ba52f5dc5a1ef4f7e5cdb6319"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "671a2a83fb03a8a36d756c23ff73f53e7007c89ea963f0aa858b91f811f6e011"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "360c1072b7ffd6a5adeda18b1bb9977d29efe423ab2a03dab55ea32a9708065e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d64b1eaf41ca895004acd750870add682d975fe5ac366dede4fadba6771f206"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ceb30dcbb23e0205c633d2ac3c997b9a67e3d0d1dc4cb34c9f2f5cfa52718b5"
    sha256 cellar: :any,                 x86_64_linux:      "502977cfbd970347fbb720f961e4aae08fb4e10252080fc295a341aac2af3f83"
  end

  # TODO: unpin go@1.26 when coder supports go 1.27
  depends_on "go@1.26" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/coder/coder/v2/buildinfo.tag=#{version}
      -X github.com/coder/coder/v2/buildinfo.agpl=true
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "slim"), "./cmd/coder"
  end

  test do
    version_output = shell_output("#{bin}/coder version")
    assert_match version.to_s, version_output
    assert_match "AGPL", version_output
    assert_match "Slim build", version_output

    assert_match "You are not logged in", shell_output("#{bin}/coder netcheck 2>&1", 1)
  end
end
