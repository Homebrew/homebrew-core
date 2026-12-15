class EntireCli < Formula
  desc "Capture AI agent sessions in your Git workflow"
  homepage "https://entire.com"
  url "https://github.com/entireio/cli/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "64df0abcea1aaf69c5df771756d8629f18fdaaed56e114061beb6b5533958178"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1e975d57458867189a7dc97ee035bb8aff8c991a8b2b0ec9e062ae4902b1b7f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c422273fcadb5d67e9f5ed000f9f32ae06d3c59aa2026630f74ef176d5a279f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c422273fcadb5d67e9f5ed000f9f32ae06d3c59aa2026630f74ef176d5a279f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1c422273fcadb5d67e9f5ed000f9f32ae06d3c59aa2026630f74ef176d5a279f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cc29cb8a2a866eaeb1bb7721e7952e4f9a2fb3576256d8a3b8eda888325d7786"
    sha256 cellar: :any,                 x86_64_linux:      "ebfc3e8b519ba0cd45542147c09112c75347031473e4a02167d60bb5ea2eab33"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X github.com/entireio/cli/cmd/entire/cli/versioninfo.Version=#{version}
      -X github.com/entireio/cli/cmd/entire/cli/versioninfo.Commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"entire"), "./cmd/entire"
    system "go", "build", *std_go_args(ldflags:, output: bin/"git-remote-entire"), "./cmd/git-remote-entire"

    generate_completions_from_executable(bin/"entire", "completion")
  end

  test do
    ENV["ENTIRE_TELEMETRY_OPTOUT"] = "1"

    assert_match version.to_s, shell_output("#{bin}/entire version")

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@test.com"
    system bin/"entire", "enable", "--agent", "claude-code", "--telemetry=false"

    assert_match "Entire CLI hooks", (testpath/".git/hooks/post-commit").read
    assert_path_exists testpath/".claude/settings.json"
    assert JSON.parse(shell_output("#{bin}/entire status --json"))["enabled"]

    assert_match "usage:", shell_output("#{bin}/git-remote-entire 2>&1", 128)
  end
end
