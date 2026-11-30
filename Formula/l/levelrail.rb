class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.20.tar.gz"
  sha256 "b4941f1fb547aee815a01e1e7e820ecc66ea603f903315d253b28cf901c7d7e6"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "d3e4bf7c84b776a0b257d60ad527e199e90de0d7734dd5f18fe1a8ff3298e849"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3157110482f8145c73117f81456b3b507ef18235af750cb9b4578088e0c5c897"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3157110482f8145c73117f81456b3b507ef18235af750cb9b4578088e0c5c897"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3157110482f8145c73117f81456b3b507ef18235af750cb9b4578088e0c5c897"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9394db2cfbf688de852c75eed427e0c835927ef3a27b3d79faab2e7e4278c042"
    sha256 cellar: :any,                 x86_64_linux:      "64588d3cb7db99d4cf6acc1b032424eb246df64e3753c0fd800952c793d7fc9d"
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
