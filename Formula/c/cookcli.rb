class Cookcli < Formula
  desc "CLI-tool for cooking recipes formated using Cooklang"
  homepage "https://cooklang.org"
  url "https://github.com/cooklang/cookcli/archive/refs/tags/v0.45.0.tar.gz"
  sha256 "d3524a240e9d64cfb8bb168a03647e2105212054039bdfa31cbb7af9ad9fb2b9"
  license "MIT"
  head "https://github.com/cooklang/cookcli.git", branch: "main"

  bottle do
    manifest_sha256 "1cf910f33c0dca24c3f46ae5d3f379ed17624a9ae1452e530e2cb83eb53c701a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e78fd46f73e5a3df8b81e60e8f87f1f144e4671228bb859aae83b487f77eb776"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c32a1ef25017fef782ade738f6e3b12435e670dc7e9e114965634ab306cadc6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "893f7aee8ab639d266db65d095419fc700d8d7105ef65316013a1d436f757c25"
    sha256 cellar: :any,                 arm64_linux:       "b529f2176d658c6603788a7645d3b78a3c35f036a9d8805bc02dd993d8db27a7"
    sha256 cellar: :any,                 x86_64_linux:      "23ca583df65399bb9c885dbbecab0581658bfb8741c88690685f6afb8ac602d1"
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
