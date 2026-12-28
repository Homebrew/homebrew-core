class Cookcli < Formula
  desc "CLI-tool for cooking recipes formated using Cooklang"
  homepage "https://cooklang.org"
  url "https://github.com/cooklang/cookcli/archive/refs/tags/v0.44.0.tar.gz"
  sha256 "17478911565f8b11585cde9329ad70870744a50d774d29625dfaaa8dc858a2f4"
  license "MIT"
  head "https://github.com/cooklang/cookcli.git", branch: "main"

  bottle do
    manifest_sha256 "0bbd1bc5f63c12c4391479d7d8ecc76716df3f4a3ebd7b9e28f2389d5b8a3dd8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e701c528411c41c2aa448eac1a47e70c3985ef91008d93abbc60b488bb715d5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f568ccb740a499ae70dbe6a503b1c4c2c048430c99d48e3b396f3dc1181cc0ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13a05795a19e60e4c281e5aa55ac2623e21f10e7987881b79b4cb96508c5bf08"
    sha256 cellar: :any,                 arm64_linux:       "1b7b385337505bd2d7d44024890eb0d7afb9e7e3cf8764330e2fd29862ee1e2b"
    sha256 cellar: :any,                 x86_64_linux:      "e40758fe01ef25f3d10f9238efa83c3b3ee0b543eb1609896c0ff0bfc120f107"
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
