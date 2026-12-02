class EntireCli < Formula
  desc "Capture AI agent sessions in your Git workflow"
  homepage "https://entire.com"
  url "https://github.com/entireio/cli/archive/refs/tags/v0.13.6.tar.gz"
  sha256 "3fc48a52d8c0113cf5b9861dd24c81e4e93d6ff963262a004507d97184db57e2"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3b16271b5601f6ebaf30f0de71c1e41f49366a3513f0bb550f50c1b99fc33df6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f8dd45054029bf3247e34ac9b1d1bc4759043237a0a37ecdfa8534bd9041843"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1f8dd45054029bf3247e34ac9b1d1bc4759043237a0a37ecdfa8534bd9041843"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1f8dd45054029bf3247e34ac9b1d1bc4759043237a0a37ecdfa8534bd9041843"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2992cf44b9bde824971685d814947edca42d61a28f6fcd04a3cb4dfb806c9843"
    sha256 cellar: :any,                 x86_64_linux:      "7ff4844546678f3a8f23b66db4c1b980e14d9b75caa2378b314b85a9ca7e80b0"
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
