class PlaywrightCli < Formula
  desc "CLI for Playwright: record/generate code, inspect selectors, take screenshots"
  homepage "https://playwright.dev"
  url "https://registry.npmjs.org/@playwright/cli/-/cli-0.1.26.tgz"
  sha256 "aaf7dc16be49b2edd4f0ead0ba40f9de46970fc8f583117a6399e0b9757cc0be"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9aac30ee1928afde4916f93808c7b110b7e027e6ed957a5150162f0d6aa713bd"
    sha256 cellar: :any_skip_relocation, all: "597bede64e604b413847fc375b2865aef68f12a6c4c31c0a08f930ff7d6e62bf"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/playwright-cli --version")
    assert_match "no browsers", shell_output("#{bin}/playwright-cli list")
  end
end
