class Babel < Formula
  desc "Compiler for writing next generation JavaScript"
  homepage "https://babeljs.io/"
  url "https://registry.npmjs.org/@babel/cli/-/cli-8.1.5.tgz"
  sha256 "f58a5831fc46eea1de02b742b0e719840a8e3d75288eaabf94550aa96c42159b"
  license "MIT"

  bottle do
    manifest_sha256 "30c0416602e7812bf9b7b9539b54f15b3f72c418c7c14263278eea309e811a2c"
    sha256 cellar: :any_skip_relocation, all: "8ca7664d20dfb458e3ce32c66ffac8f0a8231327f188513a7bf2baa75c6de05b"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"script.js").write <<~JS
      [1,2,3].map(n => n + 1);
    JS

    system bin/"babel", "script.js", "--out-file", "script-compiled.js"
    assert_path_exists testpath/"script-compiled.js", "script-compiled.js was not generated"
  end
end
