class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.174.0.tar.gz"
  sha256 "c82f4458829d1a23cf7d6832a47d4a8791a1b17404904774c8b515400f5d88bf"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "9074770ec29bdcdc8e459d6f7f629a13f26884e59708b52b50ebc62cdfd2206a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "47e7ddc73066eeeb35e5216ff1bb96e5edee30165373c505994babb1093fce7c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "166f060aead2dcec7305ee69400aab50f43a602a16e5f97fbe7e9e77cd5e2fa2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "76439da43dcd0ebb0ad170c96117bf2532c1e0ef0ae8ff995c7d88a1e0116002"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "af7c0f844ccbbf7a7f5b6a40294aeb1dedbaa946979b61323d024d25f0693082"
    sha256 cellar: :any,                 x86_64_linux:      "408f8c213f9388eadcafa9e0dc6c0779d301fbea2526c17fcf2a9a63dda66fc6"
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
