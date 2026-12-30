class Doggo < Formula
  desc "Command-line DNS Client for Humans"
  homepage "https://doggo.mrkaran.dev/"
  url "https://github.com/mr-karan/doggo/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "45c4661e87e6283b3861a716c7e9aca7352b8a49f5c077ce2a8f0ab983b4ccc3"
  license "GPL-3.0-or-later"
  head "https://github.com/mr-karan/doggo.git", branch: "main"

  bottle do
    manifest_sha256 "72e4814c2cf8f4c20322931bb45ca03f0870d6e3da99c10673b952956fdc6bc1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89a4215df988b3ec0b73133b00220792751d971c48976ab2251c3f98a9672dfc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89a4215df988b3ec0b73133b00220792751d971c48976ab2251c3f98a9672dfc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89a4215df988b3ec0b73133b00220792751d971c48976ab2251c3f98a9672dfc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8e50d4d45e9da4a559a0efc8336e24511b5082c2f45fc0bc412dc28d94ddfb27"
    sha256 cellar: :any,                 x86_64_linux:      "7cc45e18accaec12f5822d3c3cbced7588a2e9ab3ed8639b1c22c3ee4df23409"
  end

  depends_on "go" => :build

  # `test do` block performs DNS lookups
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.buildVersion=#{version} -X main.buildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/doggo"

    generate_completions_from_executable(bin/"doggo", "completions")
  end

  test do
    answer = shell_output("#{bin}/doggo --short example.com NS @1.1.1.1")
    assert_equal "hera.ns.cloudflare.com.\nelliott.ns.cloudflare.com.\n", answer

    assert_match version.to_s, shell_output("#{bin}/doggo --version")
  end
end
