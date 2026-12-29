class Babel < Formula
  desc "Compiler for writing next generation JavaScript"
  homepage "https://babeljs.io/"
  url "https://registry.npmjs.org/@babel/cli/-/cli-8.1.8.tgz"
  sha256 "8098dd721649c53c11bce5d678e1dba03afba28e4e7861e4a2ad69cc10bffcac"
  license "MIT"

  bottle do
    manifest_sha256 "347bd39e074c95e2d8008fc658ffe73f09fc8e0336306509bd57e2eef8564a1e"
    sha256 cellar: :any_skip_relocation, all: "e620f434d80b6069b1b2a2a350065a32300cf49c7b8cbe1746c7bb4f915a33fe"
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
