class Prettier < Formula
  desc "Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML"
  homepage "https://prettier.io/"
  url "https://registry.npmjs.org/prettier/-/prettier-3.10.2.tgz"
  sha256 "1b5f00bec9340b1f41217c4a094f418c6a1401f1549b640f15404fab6a1953bb"
  license "MIT"
  head "https://github.com/prettier/prettier.git", branch: "main"

  bottle do
    manifest_sha256 "d48529eacb415237da2a4700ffbd9c4dbb8fb0f81f9c5d47bcb28afef625f1eb"
    sha256 cellar: :any_skip_relocation, all: "5e8537ab81e0bfc9a82fc26c8ee31071c1f9d0afc5324f2539edcd702b13789a"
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
