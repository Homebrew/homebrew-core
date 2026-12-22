class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.8.2.tar.gz"
  sha256 "4c1178c94c121e21e695744b79cb91fca1b56c93791d39c5dd37bb501d9c71c3"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "6d204a66f78ead46e6801f49de28cfc7bf70dde750e104f1e07e668072c196eb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f384a94703eab23ae65d3969a17d311002e607acf3f15653d9d525f17a24a9e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f384a94703eab23ae65d3969a17d311002e607acf3f15653d9d525f17a24a9e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f384a94703eab23ae65d3969a17d311002e607acf3f15653d9d525f17a24a9e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "83e5f4998536b55d1a2a062247e17c73490bdba474b0071b1f889d429243530b"
    sha256 cellar: :any,                 x86_64_linux:      "3164b05bcd4d8d9cdccf3e745d962b19ef1a40638d30e30cdec89bccb1ad37dc"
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
