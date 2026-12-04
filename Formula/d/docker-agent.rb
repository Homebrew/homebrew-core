class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.170.0.tar.gz"
  sha256 "0219241b754ea414bc53d9d33aff209051c1e88064b6c08e3494e5535da6dfe8"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "6a116d40f0959a1118504e511870e7bbbefb560bae2e1b3584dfcc33388e6c31"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "33ea0662aa88d87ce5309543b5d3b12643c5099a4c7efe3aeda519a5fe8afe50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae71a089a9483537c581a5330a2eb6d4cb4fcb3895a0ca2259a62f3123b7d4fe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30dbbed2b7c8b6db94cd32a55f1c4cc613d5da2a6cbed407187669b4ea3ae781"
    sha256 cellar: :any,                 arm64_linux:       "97f16f698a9793ff20ab7acae658af494e707d8ef45251abdd1e607ecd0a1117"
    sha256 cellar: :any,                 x86_64_linux:      "ba18a84ab388752b032b2cbf209631f32903ecd6930333c516bda5a8c301836c"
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
