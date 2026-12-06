class VueLanguageServer < Formula
  desc "Vue.js language server"
  homepage "https://deepwiki.com/vuejs/language-tools"
  url "https://registry.npmjs.org/@vue/language-server/-/language-server-3.4.0.tgz"
  sha256 "275c6c908fa6d3199af717fda056503791db6e2e7ac6d735f224aadb285f86e1"
  license "MIT"

  bottle do
    manifest_sha256 "d93f6db84179f68a611fe921bc7c44fe0b3fbf17682586094dc6d5606292bd89"
    sha256 cellar: :any_skip_relocation, all: "208e1190b8716afce7470dd233ba167f2f8bdb4659e300878e591626eff7a255"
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
