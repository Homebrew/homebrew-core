class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.61.1.tar.gz"
  sha256 "290520ce62145b65a7c7cc017b341b9a6708cd21822f1687a3d1ce6631012ad6"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a0fb840ede55321c39b93803c9b0b871e355d8065fc338241ac3e09630625d97"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eda1e3a8ffe58237bfcde4846dedd72758d0eb2b7b8e1512d484c06cf07e12e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f96ef36b697a2ace8fd7529b198aaab480eb17976f03ef132b86ef9a5d420fcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1569d46776d2e9785d3728e298d17d36d4dcc02a34f92b7326a12cb4c20b5f44"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27292dcf87df994914196d796d8b43863302adc8f7d3c181fa71582ad62b2502"
    sha256 cellar: :any,                 x86_64_linux:      "a7cb3d71e3edbfdca52232ee67eac6302b01620ed118568b5989410c4f3bd5f4"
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
