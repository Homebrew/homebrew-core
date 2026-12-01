class JustLsp < Formula
  desc "Language server for just"
  homepage "https://github.com/terror/just-lsp"
  url "https://github.com/terror/just-lsp/archive/refs/tags/0.13.0.tar.gz"
  sha256 "649b2bcdc5663c2adbcd6cb8facd2244adeb7ace14cb7b2e6bc59e33b4f4487e"
  license "CC0-1.0"
  head "https://github.com/terror/just-lsp.git", branch: "master"

  bottle do
    manifest_sha256 "944401e16f9bdfa5725b2a0256a5ddd345a312e43679db22b38809ec5366d50c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c408d13dc463a60f30cc6e317d462c68f8906e96aa10a0c8f5414715cca213b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3feadb49a4333c71d45304d32aa758d341f8c181de45f5f59f3bde05abd4ba11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "202ed5481ae8b2ed6fba0b02c380f54748db15665750f322b8db70ca777014dd"
    sha256 cellar: :any,                 arm64_linux:       "bfe7d5b413c0b54ff06318403f874b07f301cc0d5b0c0318bb8fc64c8a6876b9"
    sha256 cellar: :any,                 x86_64_linux:      "7b4759f1410c6a9af395956d2612afe9c0fc6f0306a54432d43917d8a62ee13e"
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
    assert_match version.to_s, shell_output("#{bin}/just-lsp --version")

    require "open3"

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "processId": 88075,
          "rootUri": null,
          "capabilities": {},
          "trace": "verbose",
          "workspaceFolders": null
        }
      }
    JSON

    Open3.popen3(bin/"just-lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
