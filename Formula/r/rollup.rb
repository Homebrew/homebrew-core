class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.70.0.tgz"
  sha256 "2e7c4db498e6c24eba92dc179951bd7a5ba8512474d78241ef35debca546345c"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "feffa23f727446de62abcddb9d076a0fd8c7950950cdfa4105456b55769ee0d5"
    sha256 cellar: :any,                 arm64_golden_gate: "82b2298b08cd071cfc623d4849f9f60908137b413421d75a2e07af9dda32a130"
    sha256 cellar: :any,                 arm64_tahoe:       "82b2298b08cd071cfc623d4849f9f60908137b413421d75a2e07af9dda32a130"
    sha256 cellar: :any,                 arm64_sequoia:     "82b2298b08cd071cfc623d4849f9f60908137b413421d75a2e07af9dda32a130"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "30017180db76ebb35f75df0859607b0003193df560be8fcce0889508d4c4b0d1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ae161df45796e04b407c4a6eefd38591bef210e56b9f84139b8ad5f791c19f38"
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
