class Rollup < Formula
  desc "Next-generation ES module bundler"
  homepage "https://rollupjs.org/"
  url "https://registry.npmjs.org/rollup/-/rollup-4.71.0.tgz"
  sha256 "770e337a0d92b2aa53b8dc0027370fe56bcd537d4fb3077db12c8c5fba0da97e"
  license all_of: ["ISC", "MIT"]

  bottle do
    manifest_sha256 "258ae2a9cf7e2fb4d4810094797c20019ec46c65b8078c7c7cf9ba009ec3dc1c"
    sha256 cellar: :any,                 arm64_golden_gate: "4c717b5c8f54cc3ab7b2148c9bcd5fe252be788406728fcc9af714e8d205a216"
    sha256 cellar: :any,                 arm64_tahoe:       "4c717b5c8f54cc3ab7b2148c9bcd5fe252be788406728fcc9af714e8d205a216"
    sha256 cellar: :any,                 arm64_sequoia:     "4c717b5c8f54cc3ab7b2148c9bcd5fe252be788406728fcc9af714e8d205a216"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5727162fb945ae45fecb59ed42a27a41c7d37bea8b02f74476180cfe5d6da066"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d0f47e015828ddb17b227a25c6650d0a3e20a53f833116e439faa281c1e35c2b"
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
