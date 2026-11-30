class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.17.tar.gz"
  sha256 "201ae807c09a01f50d4c732fe6ecd3552e06f0986183423973085c032fc2051b"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "e2a2de5e239aa93001db799010f57c131cefafeb8bf1c19c3df9b8b8ba9edb2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f675eab34d4e218e9633f1a51f386d6eb43efd8f754a8b11c3474f8fbe253a09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f675eab34d4e218e9633f1a51f386d6eb43efd8f754a8b11c3474f8fbe253a09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f675eab34d4e218e9633f1a51f386d6eb43efd8f754a8b11c3474f8fbe253a09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0a8767fb58ec5b7c405fde95161c07329318ef6ea1ef2285e26303c332a739a8"
    sha256 cellar: :any,                 x86_64_linux:      "6364411e2076a4461fcc684c8df29a5f335858fcd6fdaf2156ac906ac97217be"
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
