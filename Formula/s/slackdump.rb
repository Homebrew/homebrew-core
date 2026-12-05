class Slackdump < Formula
  desc "Export Slack data without admin privileges"
  homepage "https://github.com/rusq/slackdump"
  url "https://github.com/rusq/slackdump/archive/refs/tags/v4.6.0.tar.gz"
  sha256 "2fa8d74790e27cd0fed29930330d54b2087140376c881eaf11aba6ac80f879bf"
  license "AGPL-3.0-only"
  head "https://github.com/rusq/slackdump.git", branch: "master"

  bottle do
    manifest_sha256 "d001c47df58cf8b57d4ed58416325b8d2f16b0122dddec1369b76f327999e085"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8dab2c298c4c8ec383abcea256b11dfaf9ee8fb8687c99ccc7c4392cb1bbe947"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8dab2c298c4c8ec383abcea256b11dfaf9ee8fb8687c99ccc7c4392cb1bbe947"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8dab2c298c4c8ec383abcea256b11dfaf9ee8fb8687c99ccc7c4392cb1bbe947"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "58b660af4f53256318fce0685561146191793bcfe1506240e9fd7481be1cb8f7"
    sha256 cellar: :any,                 x86_64_linux:      "085288e2f2fde1f0f4368949a83ec500adef093bab509249116b59cad580fa01"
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
