class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.16.tar.gz"
  sha256 "1bdfb2217c1bdee6985c8a62e2e82040798b6ac3bfb65fa1df3a503541dd20d4"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "8817daadfc5c524b4eef3673f8f764feec837f4c015791b9d17301e6b77552f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a8001df9cd5cd92aaf6ecdaac40e9e7e60f2875bd3dac894d48e3a8c798d29a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a8001df9cd5cd92aaf6ecdaac40e9e7e60f2875bd3dac894d48e3a8c798d29a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a8001df9cd5cd92aaf6ecdaac40e9e7e60f2875bd3dac894d48e3a8c798d29a8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db7f7e93e60a23ee003e9bc382abd184d56802d552556d422a377c0aea454c12"
    sha256 cellar: :any,                 x86_64_linux:      "a39148141c96dbc4d047fa2ca64c63493c75f4efbbf9a0a3fd7f9c7196a63883"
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
