class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.171.0.tar.gz"
  sha256 "dbeb0eb33005db26671b825b6eb623066d02316b448c234ed29cd2e02f1c80d7"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "614da43d9f34568ef726ce43257f7765873aafcdd875d4f25d470396a72cd156"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95cc413c5ab685d65d6cdac1f2e40c5e1099c1568a804728c16f3a8c5640a08a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "547b9a6ee941a281a320ddb19f37e4117f4b6207b14aa26f9cb2411baf8865fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f32204b6336283e18c10f32a29a2221defd3bddfd2dea75c594d15c646f423e"
    sha256 cellar: :any,                 arm64_linux:       "8190923d6f2ee9ac4e6f7c44f9ff07be028e33f6c4e30df00b3a98ebb8faa610"
    sha256 cellar: :any,                 x86_64_linux:      "fe90c60b9f24d23772994ffb69817c3b0faa78d1245535f71f10de6f541d83c3"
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
