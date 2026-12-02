class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.168.0.tar.gz"
  sha256 "c03e7361bcb44a7a06efbaa19472672080f588814884519255df1638eb4daf68"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "1f83949395eb571b0d10cfbb38421c6959ef68c316f264a2dd92c20a6e1d7def"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb19a56e621a00866a969ed0a4cf58087dce46f981a7c7f38ea28dd1e4b0e2f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "532e8baa53fa2c2179a3e80adbf480a6cd604a1f8bd97f6e74c57c6ead6ed018"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4809d21b9f979658d2490465925a49976fdc461d8d6d2db6c191c14a951f2648"
    sha256 cellar: :any,                 arm64_linux:       "b251b3137301c32481c5c13a06f45ab986108691d3f046d2fd6221a94ecf7169"
    sha256 cellar: :any,                 x86_64_linux:      "99102340576295e475ca693a3c08f506901a6745fabf15387724000fd4684680"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -X github.com/docker/docker-agent/pkg/version.Version=v#{version}
      -X github.com/docker/docker-agent/pkg/version.Commit=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"docker-agent", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"agent.yaml").write <<~YAML
      version: "2"
      agents:
        root:
          model: openai/gpt-4o
    YAML

    assert_match("docker-agent version v#{version}", shell_output("#{bin}/docker-agent version"))
    output = shell_output("#{bin}/docker-agent run --exec --dry-run agent.yaml hello 2>&1", 1)
    assert_match(/must be set.*OPENAI_API_KEY/m, output)
  end
end
