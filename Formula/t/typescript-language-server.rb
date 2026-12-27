class TypescriptLanguageServer < Formula
  desc "Language Server Protocol implementation for TypeScript wrapping tsserver"
  homepage "https://github.com/typescript-language-server/typescript-language-server"
  url "https://registry.npmjs.org/typescript-language-server/-/typescript-language-server-6.1.0.tgz"
  sha256 "7e32f3958f4ce9f6e5d7169dd091602456896d2768a62a32b5abc62ea51767b0"
  license all_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "5b8854779713b04d33b9945bd7ef840d29f275e724913ecb194c2dcfb09ef684"
    sha256 cellar: :any_skip_relocation, all: "4cfa66be35975fde5b1266d0daeb38093d71e931f98a7de647d490f4d973ab80"
  end

  depends_on "node"
  depends_on "typescript"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args

    node_modules = libexec/"lib/node_modules"
    typescript = formula_opt_libexec("typescript")/"lib/node_modules/typescript"
    ln_sf typescript.relative_path_from(node_modules), node_modules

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

    Open3.popen3(bin/"typescript-language-server", "--stdio") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
