class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.120.tar.gz"
  sha256 "c044983984a794c2803e80638ec300a165cf2c4b52f019ed3e25d0bae408e15a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0aa0b929c391efee949f1626ca3c285aac01a2ce828bfcf3cabd8bb7dd7dfd1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "edb5e2bdafd911a7a6d6a043e04dccd0bbf190a5a34b10665fd95010efe4c24d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "edb5e2bdafd911a7a6d6a043e04dccd0bbf190a5a34b10665fd95010efe4c24d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "edb5e2bdafd911a7a6d6a043e04dccd0bbf190a5a34b10665fd95010efe4c24d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61d80f7897538fe1dbdd24f342ca6b2e14116cfbb73e4edbdb1e80adaa763e5c"
    sha256 cellar: :any,                 x86_64_linux:      "8479899730bb74f4d6bedb5930b28c3ea064832ab1e97f25340770fd2cd6482a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
