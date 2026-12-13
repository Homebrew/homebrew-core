class OsctrlMcp < Formula
  desc "Fast and efficient osquery management"
  homepage "https://docs.osctrl.net/components/osctrl-mcp/"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "7221d5d8cbf54ab056384d7ee0cd1cfc95ef3421905ffc2b8079a426e5bad061"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "fb0e0ebd151aaa2785d4b37d02fad870c91faf65a8ad466236a4e962a505a140"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a44c2a413f0569f0774f5bca19cead55848b895b522b184111df677ec5962301"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bb2dc36d4f62213a8c7ae0c166e2f6edf3559fec4d0ecf8901915108add4e35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3bf9ae77f7c4a1c67cc6c6063e3a18ca9547fd748aa2b3379851abc291b0409e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1b8c6791a7dab22fdb3eab2bad9553f64b776f96cbc2f6ccf1cb97bcef114a13"
    sha256 cellar: :any,                 x86_64_linux:      "a36d9bcc776e7bdd9e0981413f491112e3417ff346a274c9420215cc8c64226f"
  end

  depends_on "go" => :build

  allow_network_access! :test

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
    system "go", "build", *std_go_args(ldflags:), "./cmd/mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osctrl-mcp --version")

    output = shell_output("#{bin}/osctrl-mcp --api-url aaa 2>&1", 1)
    assert_match "no API token", output
  end
end
