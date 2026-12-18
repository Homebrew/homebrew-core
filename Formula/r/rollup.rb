class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.0.2.tgz"
  sha256 "a7e095463aa1e530cb55971f1abc504c693ca74c0949df5aeb598a3c15003932"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "68d7431a884f126cb4e528cf567b562fd7ca3266429041980c8641f15131992b"
    sha256 cellar: :any,                 arm64_golden_gate: "190c5efad84e803f38f0d905c056baaaee4c7ab2b2c5907ade6047c793c972fe"
    sha256 cellar: :any,                 arm64_tahoe:       "190c5efad84e803f38f0d905c056baaaee4c7ab2b2c5907ade6047c793c972fe"
    sha256 cellar: :any,                 arm64_sequoia:     "190c5efad84e803f38f0d905c056baaaee4c7ab2b2c5907ade6047c793c972fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "692068d64fded78c18380151a0fa696612d9eb3ae3056c71b7674319fc3f4842"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "166954c25177519637def2d4efa6de3fb2c40fe37499101ec41155280e05ca28"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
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
