class Expert < Formula
  desc "Official Elixir Language Server Protocol implementation"
  homepage "https://expert-lsp.org"
  url "https://github.com/expert-lsp/expert/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "3610c1ff33abd3b706a8b90689fb3ae16d817fbf75409a70a31f29291ebd504e"
  license "Apache-2.0"
  head "https://github.com/expert-lsp/expert.git", branch: "main"

  bottle do
    manifest_sha256 "91cc9e50494d8b2d1c205dfc5450077205a84eeb0d9595f0542e955fad28b3e9"
    sha256 cellar: :any, arm64_golden_gate: "de4767869a85e230753199dfc296e45c66cddb9697008b41d259a8da2a5779f1"
    sha256 cellar: :any, arm64_tahoe:       "7a367e7849f0cfcbeca9e57239003eb50e055d63173965d60d8c27f140eb0ff8"
    sha256 cellar: :any, arm64_sequoia:     "ed52daa4c925389ddb8bf6cd5d6fece28faba99e0b1f9bb679ed5e7899764c6b"
    sha256 cellar: :any, arm64_linux:       "75bf62aeceeff7b4e3e9eae06f1c06be339324f030e9ffb8cb4cbf29eddcd421"
    sha256 cellar: :any, x86_64_linux:      "daf080ee3e2dac33a967d82957f4fe4c696e657e3b1dbcab3bb137789f7c4406"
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

    # Use brewed ca-certificates PEM file instead of the bundled copy
    cacerts = libexec.glob("expert/lib/*/priv/engine_source/apps/engine/deps/castore/priv/cacerts.pem").fetch(0)
    rm cacerts
    cacerts.make_relative_symlink Formula["openssl@4"].pkgetc/"cert.pem"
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
