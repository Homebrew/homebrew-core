class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.5.tar.gz"
  sha256 "8004d3d0f4c876aea01137cc48498befb5e3b5647c0a0132497bcb6e4490d30c"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "9c4ace73e194c24eceed737c2a1023479a71fb9ebd2dd228f4b6d956f17635f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2491d6703c8eb9a389b07563abce812d75e2aa62c5eae4b9714932507cde634"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2491d6703c8eb9a389b07563abce812d75e2aa62c5eae4b9714932507cde634"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2491d6703c8eb9a389b07563abce812d75e2aa62c5eae4b9714932507cde634"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ed56ee23e122c4d9b6ba3defe9958d06b99a04d6d6240c3a986d786ab7a026a"
    sha256 cellar: :any,                 x86_64_linux:      "2c0b8c30c5ac58194c8f502f3f414bc54fb1adf698706800efac79f5f12a82f1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/glincker/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/levelrail-cli version")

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
