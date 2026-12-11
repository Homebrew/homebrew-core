class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.2.tar.gz"
  sha256 "d7c2b79595257f797963c48858a820b014157d9f5ce3d81afb44c5fa280550b0"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "d1643b5c26ed3529c048ebe13c298e0da1b129df58d8200e2bb4ee722afb9029"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef598c2f022e2e3c5e75695266bad19ba74e01d29d46211f51c941010f4dcb04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef598c2f022e2e3c5e75695266bad19ba74e01d29d46211f51c941010f4dcb04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef598c2f022e2e3c5e75695266bad19ba74e01d29d46211f51c941010f4dcb04"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e31adde539fb98e946d0ded51b801956467693a47815565ea4df59cf8b9d3034"
    sha256 cellar: :any,                 x86_64_linux:      "4596681490f29680e23383f4fe99638887b350be943c0525d2377b862b7508f9"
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
