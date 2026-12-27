class Slackdump < Formula
  desc "Export Slack data without admin privileges"
  homepage "https://github.com/rusq/slackdump"
  url "https://github.com/rusq/slackdump/archive/refs/tags/v4.6.1.tar.gz"
  sha256 "2f6b5973443aec86f151806c0cb3cbfedea4a83b77567e7c19b2b3ba36eb817c"
  license "AGPL-3.0-only"
  head "https://github.com/rusq/slackdump.git", branch: "master"

  bottle do
    manifest_sha256 "bb354a6626b2302e4e37218edf27ae0e461e50ede363d3042af067a56b06ce0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "034d538117d39c042cade1b8f638fdf54d901e9918490315b2883c047533aa59"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "034d538117d39c042cade1b8f638fdf54d901e9918490315b2883c047533aa59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "034d538117d39c042cade1b8f638fdf54d901e9918490315b2883c047533aa59"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea84f7dca0c23596d658cc433ce19ff65cac95fe6529157500a42fc30bdff545"
    sha256 cellar: :any,                 x86_64_linux:      "be4018e0db34772b59df182ef1604eeff35ef908fd12def673123f2df964926c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/slackdump"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/slackdump version")

    output = shell_output("#{bin}/slackdump workspace list 2>&1", 9)
    assert_match "(User Error): no authenticated workspaces", output
  end
end
