class Tgv < Formula
  desc "Terminal genome browser with vim-like motions"
  homepage "https://github.com/zeqianli/tgv"
  url "https://github.com/zeqianli/tgv/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "6bfac78d2c7eff4aaa35970a387f52c9e40a627ea002c7fad9c923ac32b4a7c9"
  license "MIT"
  head "https://github.com/zeqianli/tgv.git", branch: "main"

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
