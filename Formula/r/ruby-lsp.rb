class RubyLsp < Formula
  desc "Opinionated language server for Ruby"
  homepage "https://shopify.github.io/ruby-lsp"
  url "https://github.com/Shopify/ruby-lsp/archive/refs/tags/v0.26.11.tar.gz"
  sha256 "231ed17b9c011361da26ef49b7cd9b75224004398ac0300d104b1bb38f4c6d82"
  license "MIT"
  revision 1
  head "https://github.com/Shopify/ruby-lsp.git", branch: "main"

  bottle do
    manifest_sha256 "fe4717bb19d1d9b4fb48bcc5b4e7d3710f4f2341e61df22fded2d39bab1a2910"
    sha256 cellar: :any, arm64_golden_gate: "15eaddfd5c629b54dbec38d8ca20f3267310f860f97d4ed7aa6e0fb9f8e1e84e"
    sha256 cellar: :any, arm64_tahoe:       "4bd1a0d9922b32668f16b15ae126fc9dbb92ff13ff9d0454a2c15db56b63986a"
    sha256 cellar: :any, arm64_sequoia:     "eddca37d969f3b46d2a863d2c9de6fc8dc070b1b54d933c85b99e47c0c411559"
    sha256 cellar: :any, arm64_linux:       "b44af1984893c2ee1409de7fd9bea7b8663ba918d5b81c1ae9551e9c1d388927"
    sha256 cellar: :any, x86_64_linux:      "4ecd0fc9d1e2e800b323e51198f4150c39b94f843554f3506bc9e1be924ac6ee"
  end

  depends_on "ruby"

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    # The lockfile has no arm64 Linux platform, so Bundler resolves again there
    # and rejects any Bundler version that the Gemfile doesn't allow.
    inreplace "Gemfile", 'gem "bundler", "~> 4.0.0"', 'gem "bundler", "~> 4.0"'

    system "bundle", "config", "set", "force_ruby_platform", "false" # due to sorbet-static
    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files libexec/"bin",
      PATH:     "#{formula_opt_bin("ruby")}:$PATH",
      GEM_HOME: ENV["GEM_HOME"]
  end

  test do
    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON
    input = "Content-Length: #{json.size}\r\n\r\n#{json}"
    output = pipe_output("#{bin}/ruby-lsp 2>&1", input, 0)
    assert_match(/^Content-Length: \d+/i, output)
  end
end
