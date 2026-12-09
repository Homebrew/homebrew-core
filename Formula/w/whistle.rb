class Whistle < Formula
  desc "HTTP, HTTP2, HTTPS, Websocket debugging proxy"
  homepage "https://wproxy.org/"
  url "https://registry.npmjs.org/whistle/-/whistle-2.10.16.tgz"
  sha256 "7a86325ee74accbd0b7ba96453d9603cef8a3b12283b18ad031ac8f86d0a4402"
  license "MIT"

  bottle do
    manifest_sha256 "7dfc4b7136bc88ad75deb54437ee1a948bbac31185972881dec65fc45274ce7b"
    sha256 cellar: :any_skip_relocation, all: "c655e8d714411174dce26b3ae735ce865b8306d91c3dafb9c5c6b622ec19208d"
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
