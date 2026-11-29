class Vtsls < Formula
  desc "LSP wrapper for typescript extension of vscode"
  homepage "https://github.com/yioneko/vtsls"
  url "https://registry.npmjs.org/@vtsls/language-server/-/language-server-0.3.0.tgz"
  sha256 "f065ff01476d71395caad2647fb56539bb80131f37081767b2aeee8586cbc0c9"
  license "MIT"

  bottle do
    manifest_sha256 "af8f587274f6f8b07b5534c3adbfadc56df500c329480d2975215baeb8bd07f7"
    sha256 cellar: :any_skip_relocation, all: "de419b0bdd589e5c05682892abd17adef45bda4568a150001a326cdcddc0659d"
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

    Open3.popen3(bin/"vtsls", "--stdio") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
