class RustAnalyzer < Formula
  desc "Experimental Rust compiler front-end for IDEs"
  homepage "https://rust-analyzer.github.io/"
  url "https://github.com/rust-lang/rust-analyzer.git",
      tag:      "2026-12-21",
      revision: "93f48034d8e96a3428438ad77da548025550bf84"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1

  bottle do
    manifest_sha256 "a26df406799f1765503a08778761e7e0240cb76074507b732cb994687e6e7e48"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "865629647bcaa4d157f107dd09e3a8a8380fc1f746329dc312c3cfc4eee8635e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc1a8df65218da79cdbeb44a46db79fb8dcf381d65100cb157be8b69f432fafb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35ea5a70d785e8f4a2f72ae9f17237fa0ec6f941cf58e80209aecc753b1bdeb0"
    sha256 cellar: :any,                 arm64_linux:       "494e15891eae966e34e28fc7a3748ba0321d40f0c27e69109b5bc38f929e0dfb"
    sha256 cellar: :any,                 x86_64_linux:      "cca4cd596c05838eef2e81fcdb254f9069b9e12fef4822ada551ef6a216a5ac1"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    cd "crates/rust-analyzer" do
      system "cargo", "install", "--bin", "rust-analyzer", *std_cargo_args
    end
  end

  def rpc(json)
    "Content-Length: #{json.size}\r\n" \
      "\r\n" \
      "#{json}"
  end

  test do
    input = rpc <<~JSON
      {
        "jsonrpc":"2.0",
        "id":1,
        "method":"initialize",
        "params": {
          "rootUri": "file:/dev/null",
          "capabilities": {}
        }
      }
    JSON

    input += rpc <<~JSON
      {
        "jsonrpc":"2.0",
        "method":"initialized",
        "params": {}
      }
    JSON

    input += rpc <<~JSON
      {
        "jsonrpc":"2.0",
        "id": 1,
        "method":"shutdown",
        "params": null
      }
    JSON

    input += rpc <<~JSON
      {
        "jsonrpc":"2.0",
        "method":"exit",
        "params": {}
      }
    JSON

    output = /Content-Length: \d+\r\n\r\n/

    assert_match output, pipe_output(bin/"rust-analyzer", input, 0)
  end
end
