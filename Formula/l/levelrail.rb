class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.1.tar.gz"
  sha256 "6981464078554c5bc8fbb84068150cd7bcd23fac1c323e6fcc7dd3ebada27a60"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "f40d46dddbb7c799e388c09c90894f60070a932f69544b4b7e7e33a0c9f40b39"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8e1236f279fb4d403042fc9e70c03d0a427e5efc5d388f0df8fc9a41805fd92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b8e1236f279fb4d403042fc9e70c03d0a427e5efc5d388f0df8fc9a41805fd92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8e1236f279fb4d403042fc9e70c03d0a427e5efc5d388f0df8fc9a41805fd92"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "26b0e6d885c2d4b068dc9f9c441be0880a25a9773b6ba84e56303246efb2cc5f"
    sha256 cellar: :any,                 x86_64_linux:      "4401191a8fc83dac462ea37f2bfd00fae0064a3515071d7b6daa7b39634379d7"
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
