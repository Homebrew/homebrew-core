class TyposLsp < Formula
  desc "Language Server for typos-cli"
  homepage "https://github.com/tekumara/typos-lsp"
  url "https://github.com/tekumara/typos-lsp/archive/refs/tags/v0.1.59.tar.gz"
  sha256 "6fd3b5d3a5bdc099280827e2a9a43ac0bd979f6bd1308e663b8a5a57ba8d1e16"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "75b570dd06a65ada2731577774840bf77653c9bb015f52e37933f8e3f9c5323d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c57021aeb34a87ded3bf7383532db140d790a4245af7b509592a607738dd14eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "78bb2a95d28e1c520a15a119965124652706b1b4957a3086597cbeae39322da1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6dfc16f7e9c628ffc02053720b59f8a8fcf82055c1e7bf1360aa5d84c8621261"
    sha256 cellar: :any,                 arm64_linux:       "3e2978141b703dd51904207f8f48cad91f49005a4aa2a4d5ce8a556206d86ece"
    sha256 cellar: :any,                 x86_64_linux:      "47ba05b22cc584ae3057e936bf923519b7c954814d7b3e630bb658a0a30a00c6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/typos-lsp")
  end

  test do
    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON
    input = "Content-Length: #{json.size}\r\n\r\n#{json}"
    output = pipe_output(bin/"typos-lsp", input)
    assert_match(/^Content-Length: \d+/i, output)
  end
end
