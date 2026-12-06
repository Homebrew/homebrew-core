class Mani < Formula
  desc "CLI tool to help you manage repositories"
  homepage "https://manicli.com"
  url "https://github.com/alajmo/mani/archive/refs/tags/v0.34.0.tar.gz"
  sha256 "71f801fb9b8325a4d2d146f8de64c6c8e29bdb6894ad37d1f0d2d27f3e2a804d"
  license "MIT"
  head "https://github.com/alajmo/mani.git", branch: "main"

  bottle do
    manifest_sha256 "fefccf7f8a14a34a7349390a65a5fe602d3841e37e093f5be03b6ed97f3a1317"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf02a896540ddef3391e5cefa08b7b4a4edcb0e8121fd765f8831883725c96dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf02a896540ddef3391e5cefa08b7b4a4edcb0e8121fd765f8831883725c96dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf02a896540ddef3391e5cefa08b7b4a4edcb0e8121fd765f8831883725c96dd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f398482b94f5d917a4e2cf3d2bc6970c9e562cc4eeda5988e0c8b1ac312c083"
    sha256 cellar: :any,                 x86_64_linux:      "0d2c88ecdb640e557a21ea1c7c524b068df9fae36ecd01664b5097797eda8d72"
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
