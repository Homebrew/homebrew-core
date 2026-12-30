class Codeburn < Formula
  desc "See where your AI coding tokens go - by task, tool, model, and project"
  homepage "https://codeburn.app/"
  url "https://registry.npmjs.org/codeburn/-/codeburn-0.10.1.tgz"
  sha256 "2790731c438da88430bd931ff91cc0599da5858e25458309ec856ead5c78aa12"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "67bfec7712e4eba787a5bac79a84b0b1387e215c63f18dc0f5471a74e1775f41"
    sha256 cellar: :any_skip_relocation, all: "962af0ba9a5dee1ace387166e27a0ccbf0f4c3a6537f00783249a3cd1cef94ee"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]

    # Build an `:all` bottle
    inreplace libexec.glob("lib/node_modules/codeburn/dist/main.js{,.map}"), "/opt/homebrew", HOMEBREW_PREFIX
  end

  test do
    output = shell_output("#{bin}/codeburn report --period today --format json")
    assert_match "\"generated\"", output
    assert_match "\"period\":", output
    assert_match "\"overview\"", output
  end
end
