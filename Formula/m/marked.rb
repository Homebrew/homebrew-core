class Marked < Formula
  desc "Markdown parser and compiler built for speed"
  homepage "https://marked.js.org/"
  url "https://registry.npmjs.org/marked/-/marked-18.4.4.tgz"
  sha256 "b898c1a4e6ffe46070b9ce2463947c11fa1a0d6c7b4fd532be280fa909cef3d1"
  license "MIT"

  bottle do
    manifest_sha256 "3553e511ce17fe53e4a20c48c25547526db4e5df0506fc27ec4bb323ad8e5d1f"
    sha256 cellar: :any_skip_relocation, all: "bf4e773e4de0056d4b7a144a296d3eb3bea82ad1601860ef4e9f59f0222b6af8"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal "<p>hello <em>world</em></p>", shell_output("#{bin}/marked -s 'hello *world*'").strip
  end
end
