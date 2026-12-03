class DockerAgent < Formula
  desc "Agent Builder and Runtime by Docker Engineering"
  homepage "https://docker.github.io/docker-agent/"
  url "https://github.com/docker/docker-agent/archive/refs/tags/v1.168.1.tar.gz"
  sha256 "5b7c94d01fd53d6022db7b8a37ddfb4dda23a4e205833e417a240f904ff1df7b"
  license "Apache-2.0"
  head "https://github.com/docker/docker-agent.git", branch: "main"

  bottle do
    manifest_sha256 "a77ecefe5f9bc1e6d782b2ee80999e839e20c5d69e99f99d08322f30d5ed2302"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64720d822a603a7fccc5efaeb3ca4cba12fc74a06d21658d017b56c0a75a6d60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2beb3770811b01449076d2004f6179f64d864dd20b5a6d81f969a1b5567944d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad3fb9b9a94571d05d0de0e50b8830fcd70b9d8c6a54916500908b1495a31ecd"
    sha256 cellar: :any,                 arm64_linux:       "31a79c297dc23df6992c849589ba4e62af9282fbc22025fe880f82dc442c5f97"
    sha256 cellar: :any,                 x86_64_linux:      "c29b152b0758e2eadb241146d7ecba97a341c47a9e92db8e7ac52a0ff895c4e9"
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
