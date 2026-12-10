class Cspell < Formula
  desc "Spell checker for code"
  homepage "https://cspell.org"
  url "https://registry.npmjs.org/cspell/-/cspell-10.7.0.tgz"
  sha256 "a951529ef6f455f557d419989c190a65ca39e9428e542e4bc7cd580a38ccb2ac"
  license "MIT"

  bottle do
    manifest_sha256 "1b3732f19628f3a94c10add01978cf7b0983dbe621afa9dcaa4ccb470bbf171a"
    sha256 cellar: :any_skip_relocation, all: "f7bfbbb4819869071e1347b13a1e6f52dc30a233e8587c59c132169896807146"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    # Skip linking cspell-esm binary, which is identical to cspell.
    bin.install_symlink libexec/"bin/cspell"

    # Replace code comment to build :all bottle
    node_modules = libexec/"lib/node_modules/cspell/node_modules"
    inreplace node_modules/"global-directory/index.js", "/opt/homebrew", ""
  end

  test do
    (testpath/"test.rb").write("misspell_worrd = 1")
    output = shell_output("#{bin}/cspell test.rb", 1)
    assert_match "test.rb:1:10 - Unknown word (worrd)", output
  end
end
