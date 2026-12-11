class VueLanguageServer < Formula
  desc "Vue.js language server"
  homepage "https://deepwiki.com/vuejs/language-tools"
  url "https://registry.npmjs.org/@vue/language-server/-/language-server-3.4.1.tgz"
  sha256 "5c41bb77c1965b9540ade47c9cd2b90e4f5e122328d50d8afa34aa4e063ac880"
  license "MIT"

  bottle do
    manifest_sha256 "a4bcc3b5ffa04df2961e2eebb7700370762d64be46086f791be8bc04c60ac51e"
    sha256 cellar: :any_skip_relocation, all: "5ba49502bc3f87599c6050f7609796de13f0f7fb4e000b222e6fb81baf438642"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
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

    Open3.popen3(bin/"vue-language-server", "--stdio") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      sleep 3
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
