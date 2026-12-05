class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.5.20.tar.gz"
  sha256 "b4941f1fb547aee815a01e1e7e820ecc66ea603f903315d253b28cf901c7d7e6"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "58bd9a63434074308369342268ec1bc30d71550ae8ebe6d0f2043be1df989c88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b54c11b4e8b2baa1bbd5177d58544c25ede8ff22e5bfd35ea7b56de06512b2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b54c11b4e8b2baa1bbd5177d58544c25ede8ff22e5bfd35ea7b56de06512b2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b54c11b4e8b2baa1bbd5177d58544c25ede8ff22e5bfd35ea7b56de06512b2f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "668331a32cbfd5421bd30898149dc8be1ece82325b076391558d383b2bb9c214"
    sha256 cellar: :any,                 x86_64_linux:      "07173eed06b1452fb763e80bbb21423e4f16322cb44c7d5d8ea9eeaf325695aa"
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
