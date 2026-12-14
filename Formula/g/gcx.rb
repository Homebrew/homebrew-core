class Gcx < Formula
  desc "CLI for managing Grafana Cloud resources"
  homepage "https://github.com/grafana/gcx"
  url "https://github.com/grafana/gcx/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "d319096fe001b271a49dc6a9a41bc8db4063644143a1da8c310929130875fe93"
  license "Apache-2.0"
  head "https://github.com/grafana/gcx.git", branch: "main"

  bottle do
    manifest_sha256 "f9981a51d318e4053eee029baa8a9b2994fd793d6ae51e02fbcc2d0e8c9ff46c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "461849423aba67423b315ff7a2a789e55c258bed3f414f3911c1ef42cc723cd8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6f597935bba63fbb9b0e5a8b4183e548701923749dcf86a2e0c0f8b559ed04e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d59e16f059ab13b1882c16620b9de7a4265fe71f8e2cafaf608ba292107b4ea3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "defee5b26193bc3ba5c12ea5b6968f37ac58d78a0bb9165bb8fc158393841177"
    sha256 cellar: :any,                 x86_64_linux:      "14157591d431e63da98d5fc189a196595df3a8cd49fa55d335ef4dd68b4cd930"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/gcx"

    generate_completions_from_executable(bin/"gcx", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gcx --version")

    system bin/"gcx", "config", "set", "stacks.test.grafana.server", "https://grafana.example.net"
    assert_match "https://grafana.example.net", shell_output("#{bin}/gcx config view")

    assert_match "unknown output format", shell_output("#{bin}/gcx commands --output bogus 2>&1", 1)
  end
end
