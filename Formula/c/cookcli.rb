class Cookcli < Formula
  desc "CLI-tool for cooking recipes formated using Cooklang"
  homepage "https://cooklang.org"
  url "https://github.com/cooklang/cookcli/archive/refs/tags/v0.43.1.tar.gz"
  sha256 "8ad05153722ec0238db4cf8088457f8237f958fc82e22168248a9595ff27f85d"
  license "MIT"
  head "https://github.com/cooklang/cookcli.git", branch: "main"

  bottle do
    manifest_sha256 "1224a015cad402ef3767acbbea2d6ff852862627315fbf18b52df574fc80daf8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82f1514eed503cc273c918a2fff673604083876997d7a95703f09aedb54f6724"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44bac0e7974e33a2ff8a8f59fd2ca27f64be9f73cd8655a8a97a6c5154d8eda5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5bf206abf40f19010300bb6277fa08bad9f07e741290a475b03437a0b682fe2"
    sha256 cellar: :any,                 arm64_linux:       "54d5bf7cd9670dbe460f2c167506b49a47a133f616dd3fbd5a75c419a9b063ba"
    sha256 cellar: :any,                 x86_64_linux:      "55cd6a4028756aa01a31dafd51298111d29b7afb1cbd1d69fa39c6bea0816c9e"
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
