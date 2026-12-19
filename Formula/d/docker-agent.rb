class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.172.0.tar.gz"
  sha256 "098372a44fb5401127900fd386424d3e078e4ea3fd71d7f0741e614d76b8fc4b"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "9d68fade97afaefb917508e05c4556259b4d5bca9aaf0662f3f751b5c7505bb1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f514772dad47f761cc11740b0682907edb0926ee95ec14d6968268449b851dd3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f96ced2b9c2694e6fa28e3ef736398c2d77cc131fc082c62a7193f884c7bf417"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "214db329522d6e809f8f622bdc59f77fa837efeddd09ce2538a92a698a49d11f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3c0be454cc41f6240c458ff35d8cf0f76a3c37a7e631afb33763e6a2ffc639c9"
    sha256 cellar: :any,                 x86_64_linux:      "76d2e53acc930c1884e7664a150c577a9ba4db980ba2100dba07bbf8e21ff894"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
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
