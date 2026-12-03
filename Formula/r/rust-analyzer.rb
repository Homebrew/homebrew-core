class RustAnalyzer < Formula
  desc "Experimental Rust compiler front-end for IDEs"
  homepage "https://rust-analyzer.github.io/"
  url "https://github.com/rust-lang/rust-analyzer.git",
      tag:      "2026-11-30",
      revision: "ba291236b586462d48adc87b4744e1499f68212b"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1

  bottle do
    manifest_sha256 "523121a8a93a4501e80a587aa0182dc1d24a91144cf0dbc1a4108d9f3829042f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4464b6952faabe51e000dbd75c08fdaee86a2a57c7926800a3479727a2cab008"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c96a00f8b6803a1e2652da9703210570265d4a6d1a4b50f80beca21335276ea2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8299d37ea79d621cdece60e35a7f9948d3c7a11ceb7eafbcce18db1c141fb1a5"
    sha256 cellar: :any,                 arm64_linux:       "efbd2d6ebdff04e9a86cbdb54e327272649a00726daf7db9a743ba635599d60d"
    sha256 cellar: :any,                 x86_64_linux:      "f692052fb53e8afb31ad97f5b34364a446c6ce71050a5ba90e7f561378c7f569"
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
