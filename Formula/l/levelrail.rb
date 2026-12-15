class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "b9a923f78d8db027eef091b070cc9339f12dd1ba7dd0c175e9c5a76fbcdf7350"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "40d90bfa5983aa19baf30e989afa2de4798908d717f764c778ab07e4b87b7f84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ccb8280b1b7da8952ef8d2bfcaa0a222f524e54c47d8333f80fe5d9e0435247"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ccb8280b1b7da8952ef8d2bfcaa0a222f524e54c47d8333f80fe5d9e0435247"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ccb8280b1b7da8952ef8d2bfcaa0a222f524e54c47d8333f80fe5d9e0435247"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "45355c98e8bd67da992c5f065f26e52cb17352301a6210f900f406b15af92978"
    sha256 cellar: :any,                 x86_64_linux:      "732a33b0c271489883eb08855d99c2eabb82e2985fddeaf8f8fc2d56ad062fb2"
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
