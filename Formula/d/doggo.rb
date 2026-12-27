class Doggo < Formula
  desc "Command-line DNS Client for Humans"
  homepage "https://doggo.mrkaran.dev/"
  url "https://github.com/mr-karan/doggo/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "b69036fa3d0d44e5097e60bb866710b6c0dbd3b8864c61915a8ce16d17aa2ba4"
  license "GPL-3.0-or-later"
  head "https://github.com/mr-karan/doggo.git", branch: "main"

  bottle do
    manifest_sha256 "13a9d734b2718b9cf3c59522f644bc91065f25adc94fb7b1754a7e099d236760"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "387c8f4239e97341180dd31a8733ce9a498da487afef45873a41a469876c28f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "387c8f4239e97341180dd31a8733ce9a498da487afef45873a41a469876c28f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "387c8f4239e97341180dd31a8733ce9a498da487afef45873a41a469876c28f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5d1c5b0fbcb1fc13b02db2b23798862e3e8858bf6eb89ab3baf26243a40107f7"
    sha256 cellar: :any,                 x86_64_linux:      "0381d0b0f9b10fd2534008241a1787b8ee192af5e89efe2f7b1b66fe7ea3e22b"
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
