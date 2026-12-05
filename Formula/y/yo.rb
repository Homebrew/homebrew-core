class Yo < Formula
  desc "CLI tool for running Yeoman generators"
  homepage "https://yeoman.io"
  url "https://registry.npmjs.org/yo/-/yo-8.0.0.tgz"
  sha256 "528386eb7b2a49536ad74b9c96cabf69a58641d36c61c018de5e96f93b47a298"
  license "BSD-2-Clause"
  head "https://github.com/yeoman/yo.git", branch: "main"

  bottle do
    manifest_sha256 "4ebea162c3b12453092d63ed96f8fe981039290b2a6c866d282e793953dfe0d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af6a941650498df8cf914ce7309f0472f434933db99a0206b25b1bf200aacf3d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af6a941650498df8cf914ce7309f0472f434933db99a0206b25b1bf200aacf3d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af6a941650498df8cf914ce7309f0472f434933db99a0206b25b1bf200aacf3d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "34442a05610f089d5fdac0cd7eaffb2e03ed1292ed8dfb523d9fd613a40a375b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "34442a05610f089d5fdac0cd7eaffb2e03ed1292ed8dfb523d9fd613a40a375b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yo --version")
    assert_match "Couldn't find any generators", shell_output("#{bin}/yo --generators")
    assert_match "Running sanity checks on your system", shell_output("#{bin}/yo doctor")
  end
end
