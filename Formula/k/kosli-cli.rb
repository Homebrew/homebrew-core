class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.66.0.tar.gz"
  sha256 "e9603282ef252f69a7ec10c99d82b932ee7a2d6a6990a56589405b224766d2f0"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ad1b29bab1d24180543a855c2a460d23ef5178e88b73b8421d6443a0a64ebc3b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5748e4d7c3951f2b11df3fa28d5e93f1d5e2b38cdbea7d1b84f641195b82b0fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93f03d27ff9f1954e87476815526117dea1dd3b9143a6a495b254f170f4e1324"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d122ce9929c5783bfdadef588ed498b6a349168c000074c04849c809a10286d1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "39afef2d95636115ca07567d5ea853fa060b369ee5c8edcdb4b1d252c37be3aa"
    sha256 cellar: :any,                 x86_64_linux:      "35344fc0c3fe40583240d993e39824b53a1b349830adf38478ed832511c5e8ce"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
