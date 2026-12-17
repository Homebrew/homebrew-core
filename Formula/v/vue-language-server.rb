class VueLanguageServer < Formula
  desc "Vue.js language server"
  homepage "https://github.com/vuejs/language-tools"
  url "https://registry.npmjs.org/@vue/language-server/-/language-server-3.4.2.tgz"
  sha256 "1c1345d623cac609da2eda7c19438f5b40daf5e17a771950604133cf318e013a"
  license "MIT"

  bottle do
    manifest_sha256 "6329fa5a1b4d703dd6cfeb2b64f5641d2cf00c4408587f2c10b9fb8e349e8489"
    sha256 cellar: :any_skip_relocation, all: "2f67c3425fd4f0b080a10f4503e1c5e52b0b9adb2cda778cba6fb9207a4974f5"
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
