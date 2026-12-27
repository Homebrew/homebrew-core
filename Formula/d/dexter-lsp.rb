class DexterLsp < Formula
  desc "Elixir LSP optimized for large codebases"
  homepage "https://github.com/remoteoss/dexter"
  url "https://github.com/remoteoss/dexter/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "aa490fdb92c48ee83a19ccbea789fa153cc5f990cbadd9c80ebe1ce26471829f"
  license "MIT"
  head "https://github.com/remoteoss/dexter.git", branch: "main"

  bottle do
    manifest_sha256 "5a0f5db097a13326f6afe6d1b28d89d8e0d2b24d2b0a0747b1b3ce5095221adc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4684a56b2ee2050a8d6c6c66c466dfc0bf2c0e9416e1ffd07a2015a9f0b904a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29ff24a68cc8e152770ee8b31ecc0c79f7940750f6b9643ffd7da64b82e9d663"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb9ec0afb0c0f29170ced88f8eba4c776d9028fa31d2337c45eeb69861e405bb"
    sha256 cellar: :any,                 arm64_linux:       "17fcdd5c64aab7556266b72816abfc1edc886bfbd29d2cfb922f126012018ee0"
    sha256 cellar: :any,                 x86_64_linux:      "a5229dbc9965b906071c4c90542c019170f3cfbcd18ac22970b6cae628c3b3aa"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :build

  conflicts_with "dexter", because: "both install `dexter` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", "-buildvcs=false", *std_go_args(output: bin/"dexter"), "./cmd"

    generate_completions_from_executable(bin/"dexter", "completion")
  end

  test do
    require "open3"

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

    Open3.popen3(bin/"dexter", "lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
