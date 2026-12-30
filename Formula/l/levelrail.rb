class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.5.tar.gz"
  sha256 "8004d3d0f4c876aea01137cc48498befb5e3b5647c0a0132497bcb6e4490d30c"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "3ebea78d19906f79a8f96640292d8128d681b3119c0a21547d7d61874535cea6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9de491eb34fc66deacc74288e9ac7be661ef16927e0502f9e202b7467fb1b0fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9de491eb34fc66deacc74288e9ac7be661ef16927e0502f9e202b7467fb1b0fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9de491eb34fc66deacc74288e9ac7be661ef16927e0502f9e202b7467fb1b0fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7212f74a81ec26523f15f6c86e9e4397e7d9f9bda0d736f2ae78a6782af51737"
    sha256 cellar: :any,                 x86_64_linux:      "24d8a7136924ecc1346a4922346428f7e81449828efd3dedcf556431968876fb"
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
