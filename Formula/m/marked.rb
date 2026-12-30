class Marked < Formula
  desc "Markdown parser and compiler built for speed"
  homepage "https://marked.js.org/"
  url "https://registry.npmjs.org/marked/-/marked-18.4.5.tgz"
  sha256 "7db5d969e99905b55ca9e87144889738676cfc248e83b59423978bcb0713c0ee"
  license "MIT"

  bottle do
    manifest_sha256 "cd34a249eff02d256ab72ff595e99b71f831b89f788af9a9c48bcf1c23f865b1"
    sha256 cellar: :any_skip_relocation, all: "0b3425d48d4512c362184afef941b732ee28f6aaacbe1693ea1c24d83722b7c4"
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
