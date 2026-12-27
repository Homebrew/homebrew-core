class Solhint < Formula
  desc "Linter for Solidity code"
  homepage "https://protofire.github.io/solhint/"
  url "https://registry.npmjs.org/solhint/-/solhint-6.2.5.tgz"
  sha256 "1cf4d8f03a5600e171fad6147e603ddd5672f3763abacdc8f2412dea40ab435e"
  license "MIT"

  bottle do
    manifest_sha256 "28428e4c10b741cff98c3ed8d8764146f1ec7b059b6453dfe0e44d3d116e3d93"
    sha256 cellar: :any_skip_relocation, all: "dc57353bbc5a151eec89e07cac86e168f9b52f7ae6e6453f7f40550ead9a18d4"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    test_config = testpath/".solhint.json"
    test_config.write <<~JSON
      {
        "rules": {
          "no-empty-blocks": "error"
        }
      }
    JSON

    (testpath/"test.sol").write <<~SOLIDITY
      pragma solidity ^0.4.0;
      contract Test {
        function test() {
        }
      }
    SOLIDITY
    assert_match "error  Code contains empty blocks  no-empty-blocks",
      shell_output("#{bin}/solhint --config #{test_config} test.sol 2>&1", 1)
  end
end
