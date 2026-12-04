class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.170.1.tar.gz"
  sha256 "0aa95715eea47f5dddb77b6ba91a838c485c7c8fe6392ca1390965715be4a3e3"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "665c5730a0918fc39e38f85531fe1dd56d9f4f1f3e969e8225c9e4b9e1402428"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfff1bcdd97c0722f37dce486bd00e3b90ac40fb99132e93c0da430520c57d12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b005091aef93190331b649a2f64172c4814e58453236431db254d2fc1b8f6faf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53b01646f0b1bec2b282219f32a91c5d75186f4f0d783a37186d052c6537bd24"
    sha256 cellar: :any,                 arm64_linux:       "3035f7092e2ebfdea20b282c3db523a77ca59c53ce1f5c5615efdaaffc1fd162"
    sha256 cellar: :any,                 x86_64_linux:      "f6cd001656a751d1743206df0d676d5c78c5faa6174104a8e1dee6877699708c"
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
