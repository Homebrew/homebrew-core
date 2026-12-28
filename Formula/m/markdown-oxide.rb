class MarkdownOxide < Formula
  desc "Personal Knowledge Management System for the LSP"
  homepage "https://oxide.md"
  url "https://github.com/Feel-ix-343/markdown-oxide/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "0d43a5f5e18e1426c1405ccff82d6a02d2e6fca4aaf25c2055a52eea662d95ac"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "009e6a96fe7835a5ff1837816a598eebdabd6ed3beb99478ccf914543ac78f9a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d91bcd264948812ba83b93cfe61d67cde74e108da8eba390a7b496daa4886b26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bbc1200d1f9602f64d2b192ead86c9a7489b398a6a4bd4eddf0ed41a19d5232"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2ac758591d217615ea77cfb832d80494af50b95d24e6d8269f27f778cdeac662"
    sha256 cellar: :any,                 arm64_linux:       "9e6294ec8e38426c6e6c63f5fd5931bdec9b9369a58e7914989d57b51a157995"
    sha256 cellar: :any,                 x86_64_linux:      "0f6e2f2b910d8c1adc8822a59a5abc72a630aace1c28c73848c7909be7573713"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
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
    assert_match(/^Content-Length: \d+/i,
      pipe_output(bin/"markdown-oxide", "Content-Length: #{json.size}\r\n\r\n#{json}"))
  end
end
