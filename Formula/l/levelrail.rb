class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "2f5d447053cfdc0587a4ce764154bd5b51829543a2db5ffea7d7caad3fe5b6cf"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "f142a714a7135b2b160ff44b6438b7120fa6a541eff88a9d7b06ceb2b11aa6fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a9308467aa20f94c03c64b371723f2d8d58ce0e3bee374d4580714efb808c5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a9308467aa20f94c03c64b371723f2d8d58ce0e3bee374d4580714efb808c5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a9308467aa20f94c03c64b371723f2d8d58ce0e3bee374d4580714efb808c5c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "df41c77c7e1cfa527d8608eec636ae00c8fe1abbee4cb466c3714f08235257a2"
    sha256 cellar: :any,                 x86_64_linux:      "b80f6fe9f23d9f433ff2eb1288a26aa8cca8e1b7c3619f1853dc18e54ff13370"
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
