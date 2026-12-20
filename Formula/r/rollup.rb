class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-5.1.0.tgz"
  sha256 "e534cc980b687f8e306b7a48cfa7337b3747116a9fe0877115acf98f8439a057"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "fa825de7fd03606be2a631eef919621d969b1d043056e5989f480a03f95d46b4"
    sha256 cellar: :any,                 arm64_golden_gate: "e976ce7d1a95470102ec7d43f57f878947e969ef3aa78c1e1ea313e52af4830b"
    sha256 cellar: :any,                 arm64_tahoe:       "e976ce7d1a95470102ec7d43f57f878947e969ef3aa78c1e1ea313e52af4830b"
    sha256 cellar: :any,                 arm64_sequoia:     "e976ce7d1a95470102ec7d43f57f878947e969ef3aa78c1e1ea313e52af4830b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d0181ad6b2734a4100367de904ffec3b194db0926eed402ba8a6ef1d9c112187"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4a657c648eb2bdf9600ed26e706ebc34c25806626352411fabdab64b24092529"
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
