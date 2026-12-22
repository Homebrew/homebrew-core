class Prettier < Formula
  desc "Code formatter for JavaScript, CSS, JSON, GraphQL, Markdown, YAML"
  homepage "https://prettier.io/"
  url "https://registry.npmjs.org/prettier/-/prettier-3.10.3.tgz"
  sha256 "ffa3b7561988ecf005bf73684c2a04364470f11c8c12834224bc8915d797467c"
  license "MIT"
  head "https://github.com/prettier/prettier.git", branch: "main"

  bottle do
    manifest_sha256 "45867ef0f879c0eb63b89b22321ba40cd2dd62f1c83e087ddcf85545af59239b"
    sha256 cellar: :any_skip_relocation, all: "8d969b77e9a8decab882e13e14fb5fc7cf7a6b60af2e40edbc2b80b44f0a8c16"
  end

  depends_on "node"

  deny_network_access!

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
