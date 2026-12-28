class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app/"
  url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.3.0/fud-ai-2.3.0-source.tar.gz"
  sha256 "e4f5b5dcfdc41b5b545647de6bf8ad5f450ade1f31d1cada95fea8ccd6c546ec"
  license "MIT"

  livecheck do
    url :stable
    regex(/^computer-v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "967ed609a26e9a0dc0f07791ae87997e43267ebc013e58ce6b9b8e7592a24d97"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dead61bf82c6e7ddc585413770858231a68ef384134ce480f7dbf5790515a5e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "beb232f92594e9d208f8dc5db9de6d343f54295bed6f66cef3814a213dfb07bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bab40e231485cf5bed67c22522b6c75019d29f58d4fc7733353ed8f371a24223"
    sha256 cellar: :any,                 arm64_linux:       "940580800cb863fb78448f352baf6e15bc0eb042b7f29d3729fccb10518873df"
    sha256 cellar: :any,                 x86_64_linux:      "dd8985d3e8a6c0b504097af579ff59e7b02551e085c94ef1ebddac9cad9ccd03"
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
