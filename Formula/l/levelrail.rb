class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.19.tar.gz"
  sha256 "2a5b4c5ee47ddb85da23f509852f3002470f46aa5c7ab0253403a9e9ae5daebb"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "29ad516d8440569a473250720f126f000dc82fdfa9fc2fec0d22294b4e687a26"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08944fb60a5ac34ed4c1e296497ff06183a16d89c10aea03547e717da99e2153"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "08944fb60a5ac34ed4c1e296497ff06183a16d89c10aea03547e717da99e2153"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08944fb60a5ac34ed4c1e296497ff06183a16d89c10aea03547e717da99e2153"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d72b52ae9794310299d3fc6315974d20c87294ec8f901609ae93de79bd42489f"
    sha256 cellar: :any,                 x86_64_linux:      "3dd19434ccb2f6aeb0c8f162f765a45043c850da20b504ca78a4a992f3de5c71"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/GLINCKER/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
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
