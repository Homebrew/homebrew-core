class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.175.0.tar.gz"
  sha256 "68a049732951aae3dae086a1e49faa6089cf66add23a836c9db28d6cad250e0d"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "281cb80c8a03f76664807ae8801086fe2c801dd0d21898443c21c87de46fb28e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfa497c6d3e149b794d215f6f29286456274f66e8b539e95783cbdc19c26a588"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5df1a5b8be16e74787f6457faaa88387dfcecb595826fc6fa58b1daf8dc2c406"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82b0067ac3bbf6fab00db2330ccea2edb5361e1b402f3d65926d5aab17a666d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "73a4c3f4c06b52f6e433c2ea8aa9af66a7c34faa905b7147c21a667e44393fab"
    sha256 cellar: :any,                 x86_64_linux:      "1cfba042b1ef9223526bdbb6354ad96772463d3a9f48c5b2779a2f71565db3d6"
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
