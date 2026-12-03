class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.69.3.tgz"
  sha256 "c99d875b342c19c1d718352d47a039e870f4d337d1211c99f8cd7fbb59a5230e"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "2bcce9c0bb24a321cad60fdaf0fe9e952d398604f78848c203d1195ae2fee687"
    sha256 cellar: :any,                 arm64_golden_gate: "0f222d0c80ac66728b457e95b1eddc4fd2f375ad137959a6e1fc8f0335a25229"
    sha256 cellar: :any,                 arm64_tahoe:       "0f222d0c80ac66728b457e95b1eddc4fd2f375ad137959a6e1fc8f0335a25229"
    sha256 cellar: :any,                 arm64_sequoia:     "0f222d0c80ac66728b457e95b1eddc4fd2f375ad137959a6e1fc8f0335a25229"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7492d79dced6c792d3da25891ae3ba7fa3c29ca70765ba0735893053592c8c5d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c81f92dedcae2cf0383b172b8635789c3e1b2e003e79f21e49475e3780dc6866"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Replace universal binaries with their native slices
    node_modules = libexec/"lib/node_modules/rollup/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node"
  end

  test do
    (testpath/"test/main.js").write <<~JS
      import foo from './foo.js';
      export default function () {
        console.log(foo);
      }
    JS

    (testpath/"test/foo.js").write <<~JS
      export default 'hello world!';
    JS

    expected = <<~JS
      'use strict';

      var foo = 'hello world!';

      function main () {
        console.log(foo);
      }

      module.exports = main;
    JS

    assert_equal expected, shell_output("#{bin}/rollup #{testpath}/test/main.js -f cjs")
  end
end
