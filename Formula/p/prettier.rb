class Prettier < Formula
  desc "Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML"
  homepage "https://prettier.io/"
  url "https://registry.npmjs.org/prettier/-/prettier-3.10.3.tgz"
  sha256 "ffa3b7561988ecf005bf73684c2a04364470f11c8c12834224bc8915d797467c"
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
