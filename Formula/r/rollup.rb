class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.1.0.tgz"
  sha256 "e534cc980b687f8e306b7a48cfa7337b3747116a9fe0877115acf98f8439a057"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "1cf39136e3c2796e95b271d0391473e411f74e7823e36286ba751f62f4927cb8"
    sha256 cellar: :any,                 arm64_golden_gate: "f418fdaa122c2a7625366aff133ea1d6790b2ebe8c07691a8f980e238fe6569e"
    sha256 cellar: :any,                 arm64_tahoe:       "f418fdaa122c2a7625366aff133ea1d6790b2ebe8c07691a8f980e238fe6569e"
    sha256 cellar: :any,                 arm64_sequoia:     "f418fdaa122c2a7625366aff133ea1d6790b2ebe8c07691a8f980e238fe6569e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8414b3e57b5ee661e3cedf03469e69dde4ed44ed147977522b961b8980b3fde"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "369062ded6ac5450d968bd29d0de9f95f6a261ab4f2885dec09bff6bebf81865"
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
