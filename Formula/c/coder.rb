class Coder < Formula
  desc "Tool for provisioning self-hosted development environments with Terraform"
  homepage "https://coder.com"
  url "https://github.com/coder/coder/archive/refs/tags/v2.39.8.tar.gz"
  sha256 "e1d46440a7d026a3fed2d75224eadbd19669a2a0a9015169992842195a4b3b46"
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
    manifest_sha256 "ed3b28e49cc6c34321bc0449273351802e7f0cef8df5badc73f5d67928526859"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "24fe111c5101a2f957973bfe6998041e815da34dd4e7eff020b621f03ff64976"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b8381935ab7e1e237b725fabaf60fe5d98defe86442c0c1b684bbc29eece38e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4edf322df6a866638d8a98b8cc2225a124d2ac76f80b3f5a77b88577d2d87e7c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f9935729d3239960c9938a349d251aee76454def36fa430ae0f2eda3131a27a"
    sha256 cellar: :any,                 x86_64_linux:      "28ac274266347318c9149e50879084143dd65dbad4ca5caa11ae93a72ee9c121"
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
