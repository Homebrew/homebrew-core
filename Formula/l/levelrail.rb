class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "37ace5eece7a773e3531b6468f73aeb02e23c1e9723d360aa9c0ff7bcf9dbfbe"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "4a13f6a6954d97c792e7a8d6a8605c8b67b9b5ba5dcbd12818d4a5927223b1e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2c5d38047ffe73ba71b77c9eb51505968cdff299f810587a3005bda54c922e53"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c5d38047ffe73ba71b77c9eb51505968cdff299f810587a3005bda54c922e53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c5d38047ffe73ba71b77c9eb51505968cdff299f810587a3005bda54c922e53"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5b84ce03f454391b4f2e9a9597212d4a983db7ee26d9f6ee0ad9f843828e79b4"
    sha256 cellar: :any,                 x86_64_linux:      "15ae5ff9878ac6a672d435a05346947bc4680fe44ec43c5186e0bd4aa9aed72a"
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
