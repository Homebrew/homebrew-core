class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.63.0.tar.gz"
  sha256 "e8e7f45624f607aea2e66693e8ea75f0b6c75b3cd61a05dde39f6f4991202353"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bba3432b5f323c8e3248cbbd5e417fa0ffef56865bb57ab0e711f29e67ddc7c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb7b9bb4f06df9670d602979ed3e6b0107d9e933602fb770ad350193c3edc47a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c8d9654930bc7c2be49fa2560c4767a98071d73ee8772eeaa7d3e1caec5cecd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8e42b4beb4904b3c1c00e2a496f3c0e3787c2980fc04f224e6febbb394d782f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "84054867608bbe18241558aade1f331d44d5a1d119c984eb7bf2e627af40d891"
    sha256 cellar: :any,                 x86_64_linux:      "5a6b032ee6a79df117e4054594cffb3ecd6e53729315f8c2417dabaa37c1ecf8"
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
