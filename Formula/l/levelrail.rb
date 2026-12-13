class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.3.tar.gz"
  sha256 "74f59b0c2155913a3c61214a50bfa4c949adafce33c551ae52b3c2d1a54e9013"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "0e6bdecf0611f513e297db32d0eb5d10e6a6fec8ebcf4434b9c338bfad1495f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e6cea711a06c277962f72cb45683452c39ba186f9af62fd1052d496f9550d18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e6cea711a06c277962f72cb45683452c39ba186f9af62fd1052d496f9550d18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3e6cea711a06c277962f72cb45683452c39ba186f9af62fd1052d496f9550d18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "246780029a4c7c14a40f388a8d1e3654947bcab28589e0d0017854a24d59ea8e"
    sha256 cellar: :any,                 x86_64_linux:      "38bd01fed4cba322139268584d11726cced57308880837332a24033ad9525394"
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
