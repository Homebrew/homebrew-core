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
    manifest_sha256 "d3b255dd051a7939a43b42b5b2a89f134ab30281a2f920f1e8610aaa3dff6c73"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3477ce8899ac97c3050ce0a728baca57b5e8f84d61bd029e913267c4dfb0ee45"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3477ce8899ac97c3050ce0a728baca57b5e8f84d61bd029e913267c4dfb0ee45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3477ce8899ac97c3050ce0a728baca57b5e8f84d61bd029e913267c4dfb0ee45"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "963f6fa02af5e1a931eb99670769c5f9e231ee87d2bca2f6dd1ca02cb0ee5d3f"
    sha256 cellar: :any,                 x86_64_linux:      "9fa8c1b49a2dc2ec1c311d4f1e80f69c2eac844807a7fd3e37c5df7ea8e2b26f"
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
