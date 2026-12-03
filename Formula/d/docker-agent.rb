class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.169.0.tar.gz"
  sha256 "8c7d5b93e0d456a588e1aaefef60641f7eba076b2c444a973a5cafbcfa9da48f"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "38cdacae24ce9f1d36a383b23a830a9227de032b981e8117fcb7ab007c9f45ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9a1cb22e1e4ea82ac6b1eb930b71f7886b1c998ec46e73f47e6e350319f45655"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "25b8a61649846b129ccf445ff734c612dca7df61004dfdc159689d3a716f015f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11251f54ced7c328a28038a3c59bc9d9c0d694f5074a0cbed29129231542df87"
    sha256 cellar: :any,                 arm64_linux:       "0f0b9aa8eb8f808e8f2cfc2f2ff7804362e3c9d384b5b9031c0c06c21f1a1dfb"
    sha256 cellar: :any,                 x86_64_linux:      "bc1bef0c489b2855c97c9389fe1b4c49c49c03807a68a31accb5071d1317a3ff"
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
