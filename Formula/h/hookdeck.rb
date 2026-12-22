class Hookdeck < Formula
  desc "Forward webhook events from Hookdeck to a local server"
  homepage "https://hookdeck.com"
  url "https://github.com/hookdeck/hookdeck-cli/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "c58b2f89a306471964add57aca18b38b5dd7123cf9506bde872331d75b66b649"
  license "Apache-2.0"
  head "https://github.com/hookdeck/hookdeck-cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "822f7b4bf82a79d7d0ff43d62cadfe50c96b44970a1f8981a5da64a523360160"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4eba9b52a7c96113fbd2ab915a92aa9f47a6df4b1bc820e5c9d340acd347007"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4eba9b52a7c96113fbd2ab915a92aa9f47a6df4b1bc820e5c9d340acd347007"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4eba9b52a7c96113fbd2ab915a92aa9f47a6df4b1bc820e5c9d340acd347007"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb4f4259d280f0434690bc12a995a879211c61c9e9aa9bb0154a335e061e15f2"
    sha256 cellar: :any,                 x86_64_linux:      "b9fdce82d2ca3cf5574e683e249a5b8cd883749ea3733f5db8008a38f245a516"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/hookdeck/hookdeck-cli/pkg/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"hookdeck", "completion",
                                         shell_parameter_format: "--shell=",
                                         shells:                 [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hookdeck --version")
    assert_match "Provide a project API key", shell_output("#{bin}/hookdeck ci 2>&1", 1)
  end
end
