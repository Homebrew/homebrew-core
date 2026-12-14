class RustAnalyzer < Formula
  desc "Experimental Rust compiler front-end for IDEs"
  homepage "https://rust-analyzer.github.io/"
  url "https://github.com/rust-lang/rust-analyzer.git",
      tag:      "2026-12-14",
      revision: "ff273878e4617eb21b16406673b1fa4faa5b6632"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1

  bottle do
    manifest_sha256 "947332289da8ad2325bcd71f42bf09c4ef756a24d5daa259832f16ee98c888ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6afe65499e54979d428acc66191f09c460a872eea1fb94b183535b82249c3afa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55187a92ae131ed1b9038e83006797a985fa9cf5c10c40c2014013c143afbd69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96c0a4a16b1dcea3d68e324ff3ef984e8719d1895ec1cca42a7f1cffadfd775b"
    sha256 cellar: :any,                 arm64_linux:       "58782d33be8cd51134f53926117e8103a8be2c0ca29eeee262747e5bf47c9289"
    sha256 cellar: :any,                 x86_64_linux:      "94151637270a2bd75b92b26d2fca60aca5cfd8422bf741a0dcbd240e258e8e31"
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
