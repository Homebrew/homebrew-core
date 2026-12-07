class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.31.tgz"
  sha256 "c9fdadf47f70fd21c1bc9d48785abacef8b3488b3b330f3ee45a682298815bd5"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c097bf0a5fe2d7ccf6ffafd409bd0020b51d8d1bdb5ec44680dc507cf3008bba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4de4ed4abc0dc52f3eccbb005869cc81b3dabcd2c4c422795ac23f3c67c2c34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4de4ed4abc0dc52f3eccbb005869cc81b3dabcd2c4c422795ac23f3c67c2c34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4de4ed4abc0dc52f3eccbb005869cc81b3dabcd2c4c422795ac23f3c67c2c34"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "08110704b277470e43105de2f75578d3851fa6925e70600c92e44f3e265a7139"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3f78145c9301d6919747a6c127b30e12b9e0fad2fda5b8ac479ad6f8343b1698"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
