class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app/"
  url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.2.0/fud-ai-2.2.0-source.tar.gz"
  sha256 "1dcf517d8288d25712d19a98bfadfca9eee1d1a0b72886bed4123c0f5efdab2d"
  license "MIT"

  livecheck do
    url :stable
    regex(/^computer-v(\d+(?:\.\d+)+)$/i)
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"fud-ai", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fud-ai --version")

    requests = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    assert_match "log_meal", pipe_output(bin/"fud-ai", requests, 0)
  end
end
