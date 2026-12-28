class RustAnalyzer < Formula
  desc "Experimental Rust compiler front-end for IDEs"
  homepage "https://rust-analyzer.github.io/"
  url "https://github.com/rust-lang/rust-analyzer.git",
      tag:      "2026-12-28",
      revision: "28ea28964d5e8630bceedf6edb1bc86b325add4a"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1

  bottle do
    manifest_sha256 "d2d9fea572e195460a9fea8ba68ab010ede0e68bf60fc6a9e9810bdd5b3f89e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "501511c96d1792a598ae3ce99eecc25575bcf7ad374c19e775a3d9c21cf12037"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8a3872d0149a25b3d5732f029e4158c09faa194005e8fa5a07f4e8678056cae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77e8e98134341d55df36b4da88cb95f248ccccec68071e5ee4323fe1c2f9542f"
    sha256 cellar: :any,                 arm64_linux:       "f2abf2c967bdd5893b8a8fb28949937b184da96e861ab4c4a45f448f16df6e79"
    sha256 cellar: :any,                 x86_64_linux:      "9ba5d6c9c492d5c6d878afce3bf3fc462d6f0057f67fabc8dc779b0306b4c237"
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
