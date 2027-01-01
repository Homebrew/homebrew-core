class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.6.tar.gz"
  sha256 "766af20a78073cd0a5d1d11a4f72e48dd6d2e47da4a3868482765c6f730d6987"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "78e3e15febc7e3fcb6ab85ec6e6c8cc73ec0c567a03529750c21c3ec28157248"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a52ea4266ec25f48839fcd7ff8517107760babe54bfd89e527add368b146cbb1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a52ea4266ec25f48839fcd7ff8517107760babe54bfd89e527add368b146cbb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a52ea4266ec25f48839fcd7ff8517107760babe54bfd89e527add368b146cbb1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "33454acbc821306a7b6626f86a4a68303976afead8d029889dd447645cc30e5b"
    sha256 cellar: :any,                 x86_64_linux:      "ff62a8010fb624f81a6fcdd7f15bad14a6d950d053967c77a90a5b53006bf8c9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/glincker/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/levelrail-cli version")

    (testpath/"compose.yaml").write <<~YAML
      services:
        web:
          image: nginx:alpine
          ports:
            - "8080:80"
    YAML

    output = shell_output("#{bin}/levelrail-cli apps validate --file #{testpath}/compose.yaml --json")
    assert_match "\"format\": \"compose\"", output
    assert_match "\"services\": 1", output
  end
end
