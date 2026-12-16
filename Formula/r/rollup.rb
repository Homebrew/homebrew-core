class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.71.1.tgz"
  sha256 "ef8b3d1436845927a7a77c59dd9111ad9bc0d617a7191b14fda9c347257f8f23"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "d4ab658ecfa56d76e0bab7b9ccf94c109d51d76434858b6e415b93de929e3fd8"
    sha256 cellar: :any,                 arm64_golden_gate: "8ff2a1e8728aa9dbcc4d1166048f299e423fd537415aefcc0b2441246a953d85"
    sha256 cellar: :any,                 arm64_tahoe:       "8ff2a1e8728aa9dbcc4d1166048f299e423fd537415aefcc0b2441246a953d85"
    sha256 cellar: :any,                 arm64_sequoia:     "8ff2a1e8728aa9dbcc4d1166048f299e423fd537415aefcc0b2441246a953d85"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bdd7d47d1d30bce3d0dde814229310aa093a66deccc69154b1254c2a5b6433a5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b9db08f3f6327fd34c4bbad7729b3a27ac3edec451a6353222ac2638b81421c3"
  end

  depends_on "node"

  allow_network_access! :build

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
