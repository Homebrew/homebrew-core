class Babel < Formula
  desc "Compiler for writing next generation JavaScript"
  homepage "https://babeljs.io/"
  url "https://registry.npmjs.org/@babel/cli/-/cli-8.1.5.tgz"
  sha256 "f58a5831fc46eea1de02b742b0e719840a8e3d75288eaabf94550aa96c42159b"
  license "MIT"

  bottle do
    manifest_sha256 "133f0093819cfd3fdc1765d42b133ffb13e6c372b859fa96a427aeca51d21b66"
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
