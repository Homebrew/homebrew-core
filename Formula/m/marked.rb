class Marked < Formula
  desc "Markdown parser and compiler built for speed"
  homepage "https://marked.js.org/"
  url "https://registry.npmjs.org/marked/-/marked-18.4.1.tgz"
  sha256 "1fff39e398ee8031cdb36acf7e9573885641553c69ffc60e40fc100924aeaad0"
  license "MIT"

  bottle do
    manifest_sha256 "ffc0a31f0e30a872abc56190e0ad84b4cf9802d39bcba5bd0a4e4b7709b3ff1c"
    sha256 cellar: :any_skip_relocation, all: "4f5ab9811e3cceff2f54437c1c07584fed28e9a6d0e12babbf780b01e57e8738"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal "<p>hello <em>world</em></p>", shell_output("#{bin}/marked -s 'hello *world*'").strip
  end
end
