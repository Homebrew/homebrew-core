class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.3.tar.gz"
  sha256 "731e67ed13f62d529bf25246ea8cfd0dc677b9c3c48dde3bf770d598c9395028"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "d38dcc1464dd253e0b712438948c8ac80a3fbd5f34974198c51a45a3b088afc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ffa1b27c9e662de513a9c965126b8545960a65f54272f78f4190fa7bfad420d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ffa1b27c9e662de513a9c965126b8545960a65f54272f78f4190fa7bfad420d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ffa1b27c9e662de513a9c965126b8545960a65f54272f78f4190fa7bfad420d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8ac01e0c8d22279ac303d52a8a372914a68b0cd048495cf2a93c23b3c2a3dd2"
    sha256 cellar: :any,                 x86_64_linux:      "0b58c8fb9db2fd77ff41b5f862dfc2053f9fbf8b504f1fe4cf10d985e2b77a45"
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
