class Expert < Formula
  desc "Official Elixir Language Server Protocol implementation"
  homepage "https://expert-lsp.org"
  url "https://github.com/expert-lsp/expert/archive/refs/tags/v0.2.7.tar.gz"
  sha256 "742f0253518a956be95d612181f7925cd125c894d8969f713fc80471c6c81bf6"
  license "Apache-2.0"
  head "https://github.com/expert-lsp/expert.git", branch: "main"

  bottle do
    manifest_sha256 "88a4327bde11970754c1fca6561016c5948394ca7e14be0d23fd2bc9c1166e64"
    sha256 cellar: :any, arm64_golden_gate: "c3a120fd6ecc6dde66aceb6255bf3ba92c75d85be7f98a46a7a56946fd75f814"
    sha256 cellar: :any, arm64_tahoe:       "415e1cc0123541cfe78db699d2d03d7e76abd37e98ed08b92726d8f776a8324d"
    sha256 cellar: :any, arm64_sequoia:     "a63b5c6744f9388bb6b0359216df82b5abb651e99f9ab78d145fd4e0e3bb19dc"
    sha256 cellar: :any, arm64_linux:       "5cb61626fd3f14f168feb52d1b5584aec8c112f5b9613d10653968bc71475cce"
    sha256 cellar: :any, x86_64_linux:      "610f016e1a565b226d53edec114c5a09af54575b03aacde3b01326142efc91a1"
  end

  depends_on "elixir" => :build
  depends_on "erlang" => :build
  depends_on "just" => :build
  depends_on "openssl@4"

  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "mix", "local.hex", "--force", "--if-missing"
    system "mix", "local.rebar", "--force", "--if-missing"
    system "just", "deps"
  end

  def install
    ENV["MIX_OS_CONCURRENCY_LOCK"] = "0"
    system "just", "install", "--prefix=#{prefix}"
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

    Open3.popen3(bin/"expert", "--stdio") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
