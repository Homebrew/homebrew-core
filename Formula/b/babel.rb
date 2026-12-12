class Babel < Formula
  desc "Compiler for writing next generation JavaScript"
  homepage "https://babeljs.io/"
  url "https://registry.npmjs.org/@babel/cli/-/cli-8.1.7.tgz"
  sha256 "9354950475086a1dd2e41eb328a27b54d7787335453e251aa1e8e733d3af4e5e"
  license "MIT"

  bottle do
    manifest_sha256 "11c480442a565776e3d45ca15031f1247ad4bfe5587392b7c8e7fe8b79876a27"
    sha256 cellar: :any_skip_relocation, all: "b30e518dd37f652ac0e8e840414ea40551ef395f3cc695bd18c68e7aaedb902e"
  end

  depends_on "node"

  allow_network_access! :build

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
