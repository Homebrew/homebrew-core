class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.70.2.tgz"
  sha256 "717a9c2e3eb4dc84cd4e4584eee543978bf10d02cd792f94b1b9c053befa8c66"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "22a685890f1a4eef02e52e32ceef1c098fbe3c560e01972a5ff79e1baceb447b"
    sha256 cellar: :any,                 arm64_golden_gate: "778a726b8e21a6a89dfbcd42cf1ad4cbdd53a2283854bb77e9fca83c54011f1f"
    sha256 cellar: :any,                 arm64_tahoe:       "778a726b8e21a6a89dfbcd42cf1ad4cbdd53a2283854bb77e9fca83c54011f1f"
    sha256 cellar: :any,                 arm64_sequoia:     "778a726b8e21a6a89dfbcd42cf1ad4cbdd53a2283854bb77e9fca83c54011f1f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a36158ef52b14405b8342cc000ba7622b712481b63cccc933f3eb8bf0ba0e9f0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "92697ecc7c66a200e891a1938e822e7efdce3803b9c91b820fc7c9b664572f2f"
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
