class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.0.2.tgz"
  sha256 "a7e095463aa1e530cb55971f1abc504c693ca74c0949df5aeb598a3c15003932"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "8a3e97bd5623a0db0c32522ad2fead5fa0f6c4d8225908968c95132fef23d475"
    sha256 cellar: :any,                 arm64_golden_gate: "865420bf6fc498bb9ac473d99919bdb062920e822ca2ce399b22e2e708f5f23e"
    sha256 cellar: :any,                 arm64_tahoe:       "865420bf6fc498bb9ac473d99919bdb062920e822ca2ce399b22e2e708f5f23e"
    sha256 cellar: :any,                 arm64_sequoia:     "865420bf6fc498bb9ac473d99919bdb062920e822ca2ce399b22e2e708f5f23e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e0ba372f57d79b9ea5c27f2eb28afe93ad7cb650f9e82e9d49cf59943a95cc1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dccf65146591184f4a24ccb1175490d1941ef1e91754bc286a90f3c171c0b956"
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
