class Tgv < Formula
  desc "Terminal genome browser with vim-like motions"
  homepage "https://github.com/zeqianli/tgv"
  url "https://github.com/zeqianli/tgv/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "6bfac78d2c7eff4aaa35970a387f52c9e40a627ea002c7fad9c923ac32b4a7c9"
  license "MIT"
  head "https://github.com/zeqianli/tgv.git", branch: "main"

  bottle do
    manifest_sha256 "aba4cf096b719b6c1ace8dff316c7b2dedb813d586fc4be3aca8ac6dc8bcd5cc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abaf86a25afd8f34d7dcd4fa8985f2c9ffe36b4dc0d1e674b9e21dbb1510b511"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93a26932957f230a352eb0eaf79ee75aa763115d4530ee49e8fb921cc54f2011"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ff4e4cc3a5acaf5601bcf0211acd171308c4449dec3325f663964ba1164d94bb"
    sha256 cellar: :any,                 arm64_linux:       "2e80f7d944bfebf6231d69fa5be0cb1ecc7a75f22946b0af19ee12e42eee10eb"
    sha256 cellar: :any,                 x86_64_linux:      "834a1e42745e6d633e02866a178c0fa410b572620ce935eeabb2d64991e7f134"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tgv")
  end

  test do
    ENV["HOME"] = testpath
    assert_match version.to_s, shell_output("#{bin}/tgv --version")
    assert_match "celegans (UCSC assembly: ce11)", shell_output("#{bin}/tgv list")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
    JSON
    output = pipe_output("#{bin}/tgv mcp", json, 0)
    assert_match "\"serverInfo\":{\"name\":\"tgv\",\"version\":\"#{version}\"}", output
  end
end
