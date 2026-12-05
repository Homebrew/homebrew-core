class Mani < Formula
  desc "CLI tool to help you manage repositories"
  homepage "https://manicli.com"
  url "https://github.com/alajmo/mani/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "570b3f912aa20607c7b1d09cebed9ce92097a53582affa0b15d839892f53e40f"
  license "MIT"
  head "https://github.com/alajmo/mani.git", branch: "main"

  bottle do
    manifest_sha256 "3323774df4c6a8cfbd95cd4d1abb235bf77d7a59340d55e233b1dee547c7db46"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1bdd7a4fdbcfb8d872a0200242626677b97bdc63798b1461558e45a98ae047aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bdd7a4fdbcfb8d872a0200242626677b97bdc63798b1461558e45a98ae047aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bdd7a4fdbcfb8d872a0200242626677b97bdc63798b1461558e45a98ae047aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "66096d20e066399c9ea988bffe1d8bf438fa4caee7188727ab9a3c56539d05cb"
    sha256 cellar: :any,                 x86_64_linux:      "cdc7e344992af40bedd0f4d253dd843c5d6b2b7f93d3151d990f20898bf999e3"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/alajmo/mani/cmd.version=#{version}
      -X github.com/alajmo/mani/core/tui.version=#{version}
      -X github.com/alajmo/mani/cmd.commit=#{tap.user}
      -X github.com/alajmo/mani/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, tags: "netgo")
    generate_completions_from_executable(bin/"mani", shell_parameter_format: :cobra)
    system bin/"mani", "gen"
    man1.install "mani.1"
  end

  test do
    assert_match "Version: #{version}", shell_output("#{bin}/mani --version")

    (testpath/"mani.yaml").write <<~YAML
      projects:
        mani:
          url: https://github.com/alajmo/mani.git
          desc: CLI tool to help you manage repositories
          tags: [cli, git]

      tasks:
        git-status:
          desc: Show working tree status
          cmd: git status
    YAML

    system bin/"mani", "sync"
    assert_match "On branch main", shell_output("#{bin}/mani run git-status --tags cli")
  end
end
