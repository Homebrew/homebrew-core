class PlaywrightCli < Formula
  desc "CLI for Playwright: record/generate code, inspect selectors, take screenshots"
  homepage "https://playwright.dev"
  url "https://registry.npmjs.org/@playwright/cli/-/cli-0.1.26.tgz"
  sha256 "aaf7dc16be49b2edd4f0ead0ba40f9de46970fc8f583117a6399e0b9757cc0be"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d22c69b594b856dd98f098fa4efabe04ab429f5632180fded37d55de66d4afbb"
    sha256 cellar: :any_skip_relocation, all: "868f9223260959d68b259b4054a2638079a22048e008d62fedca171c7f23b104"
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
