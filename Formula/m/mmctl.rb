class Mmctl < Formula
  desc "Remote CLI tool for Mattermost server"
  homepage "https://mattermost.com"
  url "https://github.com/mattermost/mattermost/archive/refs/tags/v12.2.1.tar.gz"
  sha256 "19dd7f242ef538257b491ac36eb00d622cc33b5805c101bac03546d3a2c465f2"
  license all_of: ["AGPL-3.0-only", "Apache-2.0"]
  head "https://github.com/mattermost/mattermost.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f6c70bf61dca0a7b783807a020fc302b2f51daf66397e463a85da0b683bcda8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "028843faf23b59ef894f108fc4a7a4b5b6f852d54e9595fd5848628d8f0c2d17"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "028843faf23b59ef894f108fc4a7a4b5b6f852d54e9595fd5848628d8f0c2d17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "028843faf23b59ef894f108fc4a7a4b5b6f852d54e9595fd5848628d8f0c2d17"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "37bcea488970433dbcb4f91d5311a0152f0f414c05f3f35a3538ff4a25d12e6c"
    sha256 cellar: :any,                 x86_64_linux:      "3241df00feb71c94d5d01e5ad2c998812f800924a61c02b009e42ce59455e740"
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
