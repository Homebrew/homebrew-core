class Cookcli < Formula
  desc "CLI-tool for cooking recipes formated using Cooklang"
  homepage "https://cooklang.org"
  url "https://github.com/cooklang/cookcli/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "4c823b79bc544df998b6677da238c2c6b1daaf654d70b141b9484e581d66139e"
  license "MIT"
  head "https://github.com/cooklang/cookcli.git", branch: "main"

  bottle do
    manifest_sha256 "e7cfe501600b78c5160cda4ac74b3048cf153a096c2e3909774f5d2f0bc18aa4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c76cb9b14bdbc702fbff03bba537647fc71380481a12eb0f07bdec8dab8ef5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10e56071d331f5ccbaaae1a67157f419191cc35f6729b3ad661a3c0c88887541"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "572a99b5e8e33b32a9a2197a1bb244cd58b81e02614e48be4b2e0a7062b3b32e"
    sha256 cellar: :any,                 arm64_linux:       "55c6396c39e4713c01a83aadc37550be5b776148149afbd8b233fc0eea81faa8"
    sha256 cellar: :any,                 x86_64_linux:      "60556909d92f7a03dbadc7bc0823c13a00714465d619c9aa0809eedc6e25c65a"
  end

  depends_on "node" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Build assets
    system "npm", "run", "build-css"
    system "npm", "run", "build-js"

    # Build and install the binary
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cook --version")

    (testpath/"pancakes.cook").write <<~COOK
      Crack the @eggs{3} into a #blender, then add the @plain flour{125%g},
      @milk{250%ml} and @sea salt{1%pinch}, and blitz until smooth.
    COOK
    (testpath/"expected.md").write <<~MARKDOWN
      ## Ingredients

      - *3* eggs
      - *125 g* plain flour
      - *250 ml* milk
      - *1 pinch* sea salt

      ## Cookware

      - blender

      ## Steps

      1. Crack the eggs into a blender, then add the plain flour, milk and sea salt, and blitz until smooth.
    MARKDOWN
    assert_match (testpath/"expected.md").read,
      shell_output("#{bin}/cook recipe read --format markdown pancakes.cook")
  end
end
