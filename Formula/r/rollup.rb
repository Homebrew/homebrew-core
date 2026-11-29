class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.68.9.tgz"
  sha256 "721fa56f6ef784a2a11479222c775dc6daa72de8db3aa32610d80686725df562"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "0ff3c2618e9902e2b4cdccc93c5587add663e0f19ce3ca383c8715c4095bf29d"
    sha256 cellar: :any,                 arm64_golden_gate: "f541cde241ab897ef6dc674af0ee5a8c4dea1ac51d4fc0672e9787f0fcfd8ab8"
    sha256 cellar: :any,                 arm64_tahoe:       "f541cde241ab897ef6dc674af0ee5a8c4dea1ac51d4fc0672e9787f0fcfd8ab8"
    sha256 cellar: :any,                 arm64_sequoia:     "f541cde241ab897ef6dc674af0ee5a8c4dea1ac51d4fc0672e9787f0fcfd8ab8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7c54b0a3377232eac5389a81e6a0da46f2bf16c764df3463b6cbd50a1fc7f57b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "74a2b34aff6bb5829d6f22b2d90eaa292baaf0e0b7e4bc92243bb291174666cc"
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
