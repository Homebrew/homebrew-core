class Mmctl < Formula
  desc "Remote CLI tool for Mattermost server"
  homepage "https://mattermost.com"
  url "https://github.com/mattermost/mattermost/archive/refs/tags/v12.1.1.tar.gz"
  sha256 "d253ffe5379de13d64974360aa66c0dd302e71541985b7499a7352aff5a06638"
  license all_of: ["AGPL-3.0-only", "Apache-2.0"]
  head "https://github.com/mattermost/mattermost.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "96c1b33da6da39e74b4fbdacc6f135d51097f3915268b57b9c413f5bf49fd961"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2eb4f2b4bd3af14c27c8bee1527e73f6f951c45d6900be3ad9b50ffb0d1198f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2eb4f2b4bd3af14c27c8bee1527e73f6f951c45d6900be3ad9b50ffb0d1198f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2eb4f2b4bd3af14c27c8bee1527e73f6f951c45d6900be3ad9b50ffb0d1198f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f72a90674fcb5cfaa1376c15ab52c7887af0b5bc987b320c2fb6af7caabbca0"
    sha256 cellar: :any,                 x86_64_linux:      "0ac1947b0f59e086198cc7b379c613a151564ae335b78ca13bfd2bf04496b323"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "make", "-C", "server", "setup-go-work"
    system "go", "mod", "download", "-C", "server"
  end

  def install
    # remove non open source files
    rm_r("server/enterprise")
    rm Dir["server/cmd/mmctl/commands/compliance_export*"]

    ldflags = "-X github.com/mattermost/mattermost/server/v8/cmd/mmctl/commands.buildDate=#{time.iso8601}"
    system "make", "-C", "server", "setup-go-work"
    system "go", "build", "-C", "server", *std_go_args(ldflags:), "./cmd/mmctl"

    # Install shell completions
    generate_completions_from_executable(bin/"mmctl", "completion", shells: [:bash, :zsh])
  end

  test do
    output = pipe_output("#{bin}/mmctl help 2>&1")
    refute_match(/.*No such file or directory.*/, output)
    refute_match(/.*command not found.*/, output)
    assert_match(/.*mmctl \[command\].*/, output)
  end
end
