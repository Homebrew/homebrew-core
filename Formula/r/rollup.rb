class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.69.2.tgz"
  sha256 "5c4d402b94f393754f897e5a9614d1d4a95f7b3ce53c38ab895be35bdb733749"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "3e98a6cdfad396bc2420d557395e88deba8a316c4c6d387cb88daca79777337a"
    sha256 cellar: :any,                 arm64_golden_gate: "910b6ddc805dea1ce8e367bbe9252337584f2e59cf728410335a9e19aab1afcd"
    sha256 cellar: :any,                 arm64_tahoe:       "910b6ddc805dea1ce8e367bbe9252337584f2e59cf728410335a9e19aab1afcd"
    sha256 cellar: :any,                 arm64_sequoia:     "910b6ddc805dea1ce8e367bbe9252337584f2e59cf728410335a9e19aab1afcd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8b2a82fce3f95e016a32b5fba01515071c5c8e6a67762ee3ae2da313aa42042"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f0de46f92293ec0bf950d8404560ebfb4bf8798c566d17a763ddaf9fb7675072"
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
