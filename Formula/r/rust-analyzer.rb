class RustAnalyzer < Formula
  desc "Experimental Rust compiler front-end for IDEs"
  homepage "https://rust-analyzer.github.io/"
  url "https://github.com/rust-lang/rust-analyzer.git",
      tag:      "2026-12-07",
      revision: "ab4c80c6aaef780c7f046b53bf5ecb54be4715ea"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1

  bottle do
    manifest_sha256 "638b636e34a38f521bb33a86c94e1d31b9bd888292b3775fcb87bae6cca584e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3f7f2f04e4e8962ce6b2c1769438e351e954f950a94ae141d4fa1a4e9f68156"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e87b8fc510d439383d3931cceaa21837ebce403aeefc818e0ba73712d70509d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "354d1dcc7a17e025921e5e3877f35ba080ade0fc59b02f1c6d7160a579bccecf"
    sha256 cellar: :any,                 arm64_linux:       "97dbcfc8040f28e0b5708922746a3391123eccff9a326ea91e875ce1a2fdd2e2"
    sha256 cellar: :any,                 x86_64_linux:      "e31d5479545f2a9bc5b795de28fadf2e18a2115ef6762bffcae81499b53662ab"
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
