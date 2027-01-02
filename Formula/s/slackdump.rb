class Slackdump < Formula
  desc "Export Slack data without admin privileges"
  homepage "https://github.com/rusq/slackdump"
  url "https://github.com/rusq/slackdump/archive/refs/tags/v4.6.2.tar.gz"
  sha256 "50f84e4c1ef51534e54a58c88a4f1637b1aede676ef6a523c94fdfea8b446aec"
  license "AGPL-3.0-only"
  head "https://github.com/rusq/slackdump.git", branch: "master"

  bottle do
    manifest_sha256 "779d4983eca144ebdad6f5990145ca235872d154ed0031b1fc013277cb6b32f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "095dc64eda05b5c1c4195c128e60f92f645163909faca721cf066c4ee8019dfb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "095dc64eda05b5c1c4195c128e60f92f645163909faca721cf066c4ee8019dfb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "095dc64eda05b5c1c4195c128e60f92f645163909faca721cf066c4ee8019dfb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3281a04c01702368a1104cdca34b460f3eea08af277f062bad88f170edc4f199"
    sha256 cellar: :any,                 x86_64_linux:      "42ed58e0c907af5e3b51105c7bd6c3cb3b7d9fbae0081e58da006de72fb41f1c"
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
