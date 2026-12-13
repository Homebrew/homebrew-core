class EntireCli < Formula
  desc "Capture AI agent sessions in your Git workflow"
  homepage "https://entire.com"
  url "https://github.com/entireio/cli/archive/refs/tags/v0.13.7.tar.gz"
  sha256 "ed1ae1fab7db991f83dc4c3a4be8e2b81dc5629d7fa05577aa5382becf2ab316"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5e4098833a89df896dab5d30b9bc5ca175b1cbf2ea1cb55e005849f89a9e5b9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56cd280a31d794e56433c663fb95542ecbc06ce06dd5cee73cd0aadee5701b9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56cd280a31d794e56433c663fb95542ecbc06ce06dd5cee73cd0aadee5701b9e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56cd280a31d794e56433c663fb95542ecbc06ce06dd5cee73cd0aadee5701b9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c497cb658a7f5eb19452673c74ebd378dcd92cfca7cfeed3fbec68c979350974"
    sha256 cellar: :any,                 x86_64_linux:      "6ab47c6ad2be03a8b72871fa5292a1021cf96de8520f7ec51dbcd7ca4b4fa359"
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
