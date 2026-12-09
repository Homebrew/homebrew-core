class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.70.1.tgz"
  sha256 "08a4b34f10ce7668d23aef7fa7c01859025eb3eb10de5711bc9a7db57b813d5d"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "5418251116c10a5ade3a1c1dee9d03acd119a976452f1b26e5abf6bf9fb21eb9"
    sha256 cellar: :any,                 arm64_golden_gate: "d8c519eccbe23e0e1872ab5b221428d6cdd185213152f6925cb70e43d2962928"
    sha256 cellar: :any,                 arm64_tahoe:       "d8c519eccbe23e0e1872ab5b221428d6cdd185213152f6925cb70e43d2962928"
    sha256 cellar: :any,                 arm64_sequoia:     "d8c519eccbe23e0e1872ab5b221428d6cdd185213152f6925cb70e43d2962928"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "91fb0cd93a019e24dfb83d40cebdda02c082be1ef7aebf9f4ae4beefb87e5bd2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8fbd791db4659bcf0fda4d676f84b5375d92eb9cade5303c83655f3b0357b303"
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
