class Mani < Formula
  desc "CLI tool to help you manage repositories"
  homepage "https://manicli.com"
  url "https://github.com/alajmo/mani/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "fa4eacc0a0b1aa7131f81310e4109bc1d4edb59f2a9af1fac052ffcd43b0f8ae"
  license "MIT"
  head "https://github.com/alajmo/mani.git", branch: "main"

  bottle do
    manifest_sha256 "413e09f6bedd7a8ee7c7ff9bcd57877909f45eb2793e4d11a1bf210789299fc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48a1dbb71f7f3f609f4ab469d1bfedc058fe66f9a7956a857869be53d934b845"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48a1dbb71f7f3f609f4ab469d1bfedc058fe66f9a7956a857869be53d934b845"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "48a1dbb71f7f3f609f4ab469d1bfedc058fe66f9a7956a857869be53d934b845"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bbbf81e32e0cc5fdc2bd59d8ca077b230a78ef907653ec2316a3eb1941e9cb2f"
    sha256 cellar: :any,                 x86_64_linux:      "56ac59cbbd8476fc14002ab68c03f789d4222d8faa2dd8819d50dab4e8bdc140"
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
