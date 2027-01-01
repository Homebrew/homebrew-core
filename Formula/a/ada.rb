class Ada < Formula
  desc "Headless agent for terminals, editors and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.4.tar.gz"
  sha256 "4bac5318661e94dc6ea2eb0c92cf11001d26dd61e46c31828edca569101e8944"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "57ede9b40fb0f1532e5efba6cb0dabf0ee1f82ea69a71c8b3bb897f434116df6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a92db40b027807b5fdcb1396767b95abed46509134fb0244d7d96c4de169ec22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d001e641f90924aa33a587348cd66917be40c1a6f98e4904af62f20d5d771763"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57556c688abbccc5881db6d85e112fece39cd5695bc556e80727e7866f7dc4c8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1ea854c6b67da11342c2a9c8f8e261b364ca90cacc40622960cb2463320e13a8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "770467ccf7abefdefd99b0ea363bbf2154e37d61c338f2e2b9c5bc7f57d5eee4"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build", "VERSION=#{version}", "OUTPUT=#{bin}/ada"
  end

  test do
    ENV["ADA_OFFLINE"] = "1"
    request = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":2}}
    JSON
    result = JSON.parse(pipe_output("#{bin}/ada acp", request, 0)).fetch("result")
    assert_equal 2, result.fetch("protocolVersion")
    assert_equal version.to_s, result.dig("info", "version")
  end
end
