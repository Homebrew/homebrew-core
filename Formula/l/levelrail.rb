class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "962d3d6979dc2448f5e2d62df95efcd5db1d8599d20994918ffb30deb99add3d"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "2630063a9c9ad25b12beef6e59d7267629cacb92325bca08ef6d61d2277f6026"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21e35cf1103f360855ab27c653f44b124c76df5ca7eb8d89da39590f9cf4b619"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21e35cf1103f360855ab27c653f44b124c76df5ca7eb8d89da39590f9cf4b619"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21e35cf1103f360855ab27c653f44b124c76df5ca7eb8d89da39590f9cf4b619"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "868efad35a8e7a9ff9817189d2494752731f22bed4155beffc68f82b4cfdefd6"
    sha256 cellar: :any,                 x86_64_linux:      "90cb40831b0ca61ef52f56ff700f87c0e5542b2f2f527232b89838e9feb758a7"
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
