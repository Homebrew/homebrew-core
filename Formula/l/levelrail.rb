class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.1.1.tar.gz"
  sha256 "14e0bdca9acfa2a2b0ee5aa94f7a597f9e2e5e79d1630b662a23696645541f65"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "3ab1a513942f37bfcb4baec475241bb52cac1e0ac8d7a372233d874a762bcc13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fad4f277d49f2af8c62fa97f3f3c92b331288c83c84c6aea61c96bdd58cf6efa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fad4f277d49f2af8c62fa97f3f3c92b331288c83c84c6aea61c96bdd58cf6efa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fad4f277d49f2af8c62fa97f3f3c92b331288c83c84c6aea61c96bdd58cf6efa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "98cb339aa0f795933db75762c0104ac2863865a1e4d6a8469de27883de57664e"
    sha256 cellar: :any,                 x86_64_linux:      "b496e3a7ee702dd2ba3dbdc456d7d7ecd86929a05ddbd6d6c5d9e4f00fe08cbe"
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
