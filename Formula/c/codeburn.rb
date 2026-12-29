class Codeburn < Formula
  desc "See where your AI coding tokens go - by task, tool, model, and project"
  homepage "https://codeburn.app/"
  url "https://registry.npmjs.org/codeburn/-/codeburn-0.10.1.tgz"
  sha256 "2790731c438da88430bd931ff91cc0599da5858e25458309ec856ead5c78aa12"
  license "MIT"

  bottle do
    manifest_sha256 "23a43818a44c41d7fececb2d2dccd0ab254236c7c83e1b5ec21c5d9e58ccd835"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4c362a44e8b12aac2a6491f6316aa5d0c43f74496462f439bb2f43d8605f133"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f4c362a44e8b12aac2a6491f6316aa5d0c43f74496462f439bb2f43d8605f133"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4c362a44e8b12aac2a6491f6316aa5d0c43f74496462f439bb2f43d8605f133"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "36b0b2b4bd12a00218ebae90d986b9bc8a6811f4cc92d2b5f824a16815f0c5fa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36b0b2b4bd12a00218ebae90d986b9bc8a6811f4cc92d2b5f824a16815f0c5fa"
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
