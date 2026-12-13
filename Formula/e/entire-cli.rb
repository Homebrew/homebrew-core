class EntireCli < Formula
  desc "Capture AI agent sessions in your Git workflow"
  homepage "https://entire.com"
  url "https://github.com/entireio/cli/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "7b6d1656d3fcbc9db27660653c5688e2ed51b76e0d7250270c6805deeb9c0a63"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "64df07c32cc28fcc49b10d6c0581e921647c0b06cb88737d48c4668edd79a073"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02c071497ecd6c17075c2f0efdd01ed2534479565fdf1e3da3b8a8275bcba103"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02c071497ecd6c17075c2f0efdd01ed2534479565fdf1e3da3b8a8275bcba103"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02c071497ecd6c17075c2f0efdd01ed2534479565fdf1e3da3b8a8275bcba103"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca985afda1e540e7cb82974b1add1ca82b0529709c92bbf53d8ba99e9f20e627"
    sha256 cellar: :any,                 x86_64_linux:      "94efe41d181961644a8ddfe56d657d0e3c7c2a03bcd90c56fa2daa2e4cd00c03"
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
