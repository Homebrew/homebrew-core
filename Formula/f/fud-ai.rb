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

  bottle do
    manifest_sha256 "f8ffb0128bd5ca51d176fc320051f2413334ec165cdb6593fbd093a9af09cd7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "11f688ca0b69698e12c58980ceefbc9381190210c9b840ca6f67bd0a48b27b29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd8812ee77226020d7bb8ab541437a5841b5bdaaf3326b6444a2a41f5899f8df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "900ae9d0bafeab23295647602718c595b3676c1c2a735c633a58bcedde0032fb"
    sha256 cellar: :any,                 arm64_linux:       "5288b97a8867c8915a23693ed5a76a6237f54e99c46209fce92e2e72f60c2dc2"
    sha256 cellar: :any,                 x86_64_linux:      "e842d6e2f8969cce43bb5834cbc56f8849fc335c2d50ead7ab2df43b84e941c1"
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
