class Whistle < Formula
  desc "HTTP, HTTP2, HTTPS, Websocket debugging proxy"
  homepage "https://wproxy.org/"
  url "https://registry.npmjs.org/whistle/-/whistle-2.10.16.tgz"
  sha256 "7a86325ee74accbd0b7ba96453d9603cef8a3b12283b18ad031ac8f86d0a4402"
  license "MIT"

  bottle do
    manifest_sha256 "b438a6d7aa0c54e78a5fb53739fe8c502d081f620ef22065bd1ccd7c9f49c285"
    sha256 cellar: :any_skip_relocation, all: "a6503ae25ad4c36875599a672b93b907e8f5f7a44eebb852f0dffae5050e1470"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"package.json").write('{"name": "test"}')
    system bin/"whistle", "start"
    system bin/"whistle", "stop"
  end
end
