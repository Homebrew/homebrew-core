class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.2.0.tgz"
  sha256 "748d8b3816bbf18c1d49c0d6d851452a19274296adc8fed283cdce305f757501"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "d16b27ec31f0edbd04038c6b3198a7b0a5408a6acd2546f9002ea375c511317b"
    sha256 cellar: :any,                 arm64_golden_gate: "3b6f490d4e19bcfb3f477488cc25b63093a31e30d17ff50b951f1f3735fafc51"
    sha256 cellar: :any,                 arm64_tahoe:       "3b6f490d4e19bcfb3f477488cc25b63093a31e30d17ff50b951f1f3735fafc51"
    sha256 cellar: :any,                 arm64_sequoia:     "3b6f490d4e19bcfb3f477488cc25b63093a31e30d17ff50b951f1f3735fafc51"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "91e31b1ac96ffb94f5d6d094a742328d5b067947c894f9bb91110d3a90f2d8e9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "185f9401e955cb3002340640adf675b7916c05ce2b17158925a110c57acde445"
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
