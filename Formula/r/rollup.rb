class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.69.1.tgz"
  sha256 "a902318be608d657768e083371fc5b39d80baafab6952276f670c2ecbd7438f6"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "53118ba5ced7f9650045021362ba4a062ecdd06714d7d6d64a01f59b35aa798e"
    sha256 cellar: :any,                 arm64_golden_gate: "2d3a001dceca8e8e2f5c86f35f48a5b1a825ea6a496537708a4a3ada8499109b"
    sha256 cellar: :any,                 arm64_tahoe:       "2d3a001dceca8e8e2f5c86f35f48a5b1a825ea6a496537708a4a3ada8499109b"
    sha256 cellar: :any,                 arm64_sequoia:     "2d3a001dceca8e8e2f5c86f35f48a5b1a825ea6a496537708a4a3ada8499109b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb881a2894d71937b06378108082b0487ca22bc31804a51b9006b368caca3ddf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d3335a62161e2fd3f26c85276e43d7117761e799d0f145004083af9fa5a67227"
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
