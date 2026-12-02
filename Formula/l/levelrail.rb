class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.18.tar.gz"
  sha256 "93fc743997bb5b7b9f9c2493fb58d3476a09f42ff1281fecab490415a9aacdb0"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "def90f72096404b4280504bc75ff9287188bfb3d2654bae8eea9d7c693b44308"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8e9fad0c1aa1011370445fef2d4a3784775c1510b3a1e1f4cce5337c2a5b425"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8e9fad0c1aa1011370445fef2d4a3784775c1510b3a1e1f4cce5337c2a5b425"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8e9fad0c1aa1011370445fef2d4a3784775c1510b3a1e1f4cce5337c2a5b425"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e02d9639bd2e96495edf5d968abdb53461fdb062edf1db8da0101f64d76058ee"
    sha256 cellar: :any,                 x86_64_linux:      "d5fa3bc11f166c98e94a1aae7c2bac04a47a52a1b2f21a78140e7a6e81d5ac5a"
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
