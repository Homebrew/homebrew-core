class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.2.1.tgz"
  sha256 "a57002ab036ef526ffd5871240d1abbb95e790d9c6ffca07ad174b55e4dd1158"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "45630f572dab126eca7d797226762338420bb6dcd2a64c426c559f2ddede1916"
    sha256 cellar: :any,                 arm64_golden_gate: "01971dd338e24923f2d9f0e883ca66d3ea0fe68cd454eb9f9c7584b35c64da19"
    sha256 cellar: :any,                 arm64_tahoe:       "01971dd338e24923f2d9f0e883ca66d3ea0fe68cd454eb9f9c7584b35c64da19"
    sha256 cellar: :any,                 arm64_sequoia:     "01971dd338e24923f2d9f0e883ca66d3ea0fe68cd454eb9f9c7584b35c64da19"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "29e279d370f6ed0148bbff6d0f6ff8bebac60022c3054034669af36a86e6138b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "928e36c8bc9654c4bbb26f80c2571d6e5d92df691de64d5643b9b31b518bd6d6"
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
