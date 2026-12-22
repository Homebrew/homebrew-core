class Marked < Formula
  desc "Markdown parser and compiler built for speed"
  homepage "https://marked.js.org/"
  url "https://registry.npmjs.org/marked/-/marked-18.4.2.tgz"
  sha256 "87595069257039c0e0930d33d33db2a85dc94fe90035d3ee177832425b99d9df"
  license "MIT"

  bottle do
    manifest_sha256 "f8e13ddb795f426a81fd369f4aa921616625580cc272669370be764293b95374"
    sha256 cellar: :any_skip_relocation, all: "10b15a82a7b2a241df6f5921c19ca29f2086d6b14adac4b71c2f67b1c1b57f37"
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
