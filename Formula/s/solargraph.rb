class Solargraph < Formula
  desc "Ruby language server"
  homepage "https://solargraph.org"
  # Must be git, because solargraph.gemspec uses git ls-files
  url "https://github.com/castwide/solargraph.git",
      tag:      "v0.63.0",
      revision: "841781eb554d69608c998567c51b8bd87a640d8c"
  license "MIT"

  bottle do
    manifest_sha256 "d8969d71b9610b8b92d0367c370bb994024202fbc6166e3e38ec76f3c66295ce"
    sha256 cellar: :any, arm64_golden_gate: "a09f77ec4d2fca1fa16f15145db2ccbdb84190cc10fa198526e60cdb78f85f2d"
    sha256 cellar: :any, arm64_tahoe:       "fe7d11bb959e4d4cb8ee1590ed5fbb2e0cb6c3f0129ecc852d032b7b0eb0fb91"
    sha256 cellar: :any, arm64_sequoia:     "984a98a7d377aa2a35a59e6380b3a804a4d2c3df1155f0d1338dc1d10f0e68a8"
    sha256 cellar: :any, arm64_linux:       "15de64bd780a78ae8c41958b9b15a6425f52010c00970c402953d10cebca3d6b"
    sha256 cellar: :any, x86_64_linux:      "a322fb20a632f4f64527612c3c0749e6e75f38da28495a747f69da47d3ae1ecd"
  end

  depends_on "ruby"
  depends_on "xz"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    ENV["GEM_HOME"] = libexec
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "#{name}-#{version}.gem"
    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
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

    Open3.popen3(bin/"solargraph", "stdio") do |stdin, stdout, _, _|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      sleep 3
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
