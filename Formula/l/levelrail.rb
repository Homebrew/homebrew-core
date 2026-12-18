class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.8.1.tar.gz"
  sha256 "65556772a3700a12e5b07897546fc4d632b5988bd90eb92fcf9d0ab772649e09"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "0877a08cf71eb625be7358607dae99bc368748acf28719128309894706134fce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "adfbf4d3c13c095f6b315b622b41ff1569af299990d50ce6ae1652035868b5ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "adfbf4d3c13c095f6b315b622b41ff1569af299990d50ce6ae1652035868b5ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "adfbf4d3c13c095f6b315b622b41ff1569af299990d50ce6ae1652035868b5ef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "698265fe052464f634d9677895128146f81d121c280c1e9be422a2e23ee48c16"
    sha256 cellar: :any,                 x86_64_linux:      "c11962c7e49b248d427efca70f07a1128b2375b4676b41a960d5265a7e82183a"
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
