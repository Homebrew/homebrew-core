class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "e1b9b95c805e47111fc0328f9c9c60c3eaa0b39f8b13e7d2447d5335522b9191"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "461341e6de21cd05937bcb0587cb35996193ca9c86ae900503250666e9e83288"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4e23693e9f6c4a27e5f5c88ef8d61ecea18e390db8086868c6315ca6b51a781"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4e23693e9f6c4a27e5f5c88ef8d61ecea18e390db8086868c6315ca6b51a781"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4e23693e9f6c4a27e5f5c88ef8d61ecea18e390db8086868c6315ca6b51a781"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "87d297c91283d964aea39a70998918069cc57c60eb9bc1f4187f29c44355f626"
    sha256 cellar: :any,                 x86_64_linux:      "74b983e7c88bbfc8c5d9657de689300d884c6d8e52a269a5b56d6522a4132960"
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
