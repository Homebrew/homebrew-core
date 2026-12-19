class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.65.6.tar.gz"
  sha256 "be6174d6c6f06a1b709b988289bcbee9ee1b3ac614ed3cb77935877ed1296e84"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7d241504ddca59f163f1da7694a527883e72b67b35c324787f149b1b8a0ae0aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ddfc33389cd21756cf129bc97edea11af222505d8792af3bafbf9df1de16aa70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69b56a5ca7a84509a46287d067c5fd112bf3d6eee4bd45c3adcea5bb32a0e41e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ba5a4d40851f61a02a359f80987dd061be88c955b45c6c3a6e31b5e037e95b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8de2f53a65b331bd0718f7235aab1b30ce2604507869ee5d88c59ee98d9fb18f"
    sha256 cellar: :any,                 x86_64_linux:      "2b2320d01fe9e260e09f02d1691e4cb2974275cbbd7c6ca963fadde25afe67b0"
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
