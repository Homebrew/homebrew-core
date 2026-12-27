class OsctrlCli < Formula
  desc "Fast and efficient osquery management"
  homepage "https://osctrl.net"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "9deeff1b36eec10719f7c076ece917e1cfbd50bbe8043a3aa73b0534821005cf"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "d529fdd7a414c2546f3169825b2f3f3769c72947c951e972bf51e142513320c8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab68b51fd5f7e556cc3a62cfe942093f8a2421fad885813b929fdc93741ebf5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ea237da152f356ead4ae62ed3a230b8270ed7008616b8de39eff991a9257bab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "da2055a112192f3f29fd2ff6e9f519d361ada3f37ca615cb2bf2fea61c82f381"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d08451055ab972a61bdcca2e9525c0fb767c65ab7c87e9a608b4983d11e398c9"
    sha256 cellar: :any,                 x86_64_linux:      "be4d032b94b6599cd0bc9d94ff40b68ce5c7cc67ce991159119c2ac9d0e39c1f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    commit = build.head? ? Utils.git_head : Utils::Git.get_tar_commit_id(cached_download)
    ldflags = %W[
      -X main.buildVersion=#{version}
      -X main.buildCommit=#{commit}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osctrl-cli --version")

    output = shell_output("#{bin}/osctrl-cli check-db 2>&1", 1)
    assert_match "failed to create backend", output
  end
end
