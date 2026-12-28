class Gcx < Formula
  desc "CLI for managing Grafana Cloud resources"
  homepage "https://github.com/grafana/gcx"
  url "https://github.com/grafana/gcx/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "477d193599aaaa4d76d4a768804a55eb1b5975c9169bd89d5103c3b8b4f4301d"
  license "Apache-2.0"
  head "https://github.com/grafana/gcx.git", branch: "main"

  bottle do
    manifest_sha256 "e9780d7abe86b57c9e263b77a062aba38723ac493ebd106052389d7bb10b5320"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d48b18cfae0e1a863a2dea39a1945bb8f544caf26f049337bdbd23ec309aa076"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "76e7f8be87b658e0272015cd8ba3ce12735c3cac8d94a5691cbe508965a38e26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "46877f90469a03dbfad84573b37f76af6bde9798cdee98a6c23d95d554716ae2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4069a628214262988d8372372072f51d612ae87b2c8e0329bfc05daa466b600"
    sha256 cellar: :any,                 x86_64_linux:      "7a9a45f87f8ad18e932fce64a9995397d9b80334941107a63f761fe97f07ce4d"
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
