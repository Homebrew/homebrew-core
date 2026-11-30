class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.69.0.tgz"
  sha256 "a72e468d0310c1514b80ace50d8e10df8dcf1873b3cf920b82dcb643a587e152"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "69d544e8eb13a67c158b5ec4acad13696c46188c9eba96deba6b6486216c942e"
    sha256 cellar: :any,                 arm64_golden_gate: "f2b592cc3ce3397555b7d5dd6d88543f0e7b0592e536e46c4c70c2b5a42881b8"
    sha256 cellar: :any,                 arm64_tahoe:       "f2b592cc3ce3397555b7d5dd6d88543f0e7b0592e536e46c4c70c2b5a42881b8"
    sha256 cellar: :any,                 arm64_sequoia:     "f2b592cc3ce3397555b7d5dd6d88543f0e7b0592e536e46c4c70c2b5a42881b8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab1c78dd34689a60d547064309c37ac39a0e0577d6d40f98b0c32912becb4c7b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e8e8927ae3b7d47a34c9d435356b59c642de4cdc4a4ac3fd7c0e4373d7f7b67f"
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
