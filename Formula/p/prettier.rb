class Prettier < Formula
  desc "Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML"
  homepage "https://prettier.io/"
  url "https://registry.npmjs.org/prettier/-/prettier-3.10.2.tgz"
  sha256 "1b5f00bec9340b1f41217c4a094f418c6a1401f1549b640f15404fab6a1953bb"
  license "MIT"
  head "https://github.com/prettier/prettier.git", branch: "main"

  bottle do
    manifest_sha256 "43328ef09fc5de58e1470b48e4cab5ae73fec20e3bf69b219c25c0ea8ae44bc6"
    sha256 cellar: :any_skip_relocation, all: "cbc342df36f71ceb4232a65a1de0ea68434df52acfff370e36622fdce4ee79ea"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test.js").write("const arr = [1,2];")
    output = shell_output("#{bin}/prettier test.js")
    assert_equal "const arr = [1, 2];", output.chomp
  end
end
