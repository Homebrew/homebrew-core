class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.142.3.tar.gz"
  sha256 "ec457d0173f1b3eb8c67cf9c510237b378e1b5830aa62a33623b863772f8f0be"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3d695cc109286f8347f4719d0882a35349000eacd182694d1dd8bc419d1199f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0126bda6b2a1e2723f3c55fd6da5845946d5eb3ee8cabf621df7ebe80f3de579"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0126bda6b2a1e2723f3c55fd6da5845946d5eb3ee8cabf621df7ebe80f3de579"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0126bda6b2a1e2723f3c55fd6da5845946d5eb3ee8cabf621df7ebe80f3de579"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1801ec6874017e42a15a184c1e7cf574ab059ccbc0fdcf8a72872092120ed617"
    sha256 cellar: :any,                 x86_64_linux:      "9db4fd7cca909844be8da205ceed734afc0c18d16a17caf3dccc59a4fbb7de26"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/chainloop-dev/chainloop/app/cli/cmd.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"chainloop"), "./app/cli"

    generate_completions_from_executable(bin/"chainloop", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chainloop version 2>&1")

    output = shell_output("#{bin}/chainloop artifact download 2>&1", 1)
    assert_match "chainloop auth login", output
  end
end
