class VueLanguageServer < Formula
  desc "Vue.js language server"
  homepage "https://github.com/vuejs/language-tools"
  url "https://registry.npmjs.org/@vue/language-server/-/language-server-3.4.4.tgz"
  sha256 "640c0f6ce04f38f9f7e9b4ba394877fe2e59ef0e5bd18dad00f3c41447050c58"
  license "MIT"

  bottle do
    manifest_sha256 "243283b3c6412c6c354c3c26320401b91277c8b5fa51c1d96cdedc9d1cf89a83"
    sha256 cellar: :any_skip_relocation, all: "ead8b71afd27614eff0a36c9147542775b48e6399165895a9ca79c9da3272c74"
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
