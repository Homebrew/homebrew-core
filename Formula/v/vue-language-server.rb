class VueLanguageServer < Formula
  desc "Vue.js language server"
  homepage "https://github.com/vuejs/language-tools"
  url "https://registry.npmjs.org/@vue/language-server/-/language-server-3.4.5.tgz"
  sha256 "0ee6f5fa109260b416686fd005cd937a0d14ce9120bf6671c778383fc042e1e3"
  license "MIT"

  bottle do
    manifest_sha256 "8cd15b1a84de5a01031be0d3c5833350e5941cb261f5fe5cf03d3b10e5360c25"
    sha256 cellar: :any_skip_relocation, all: "68a40fac235a591a2689410b4c78f3de8e5e5635ad04e56767710d498fe5596f"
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
