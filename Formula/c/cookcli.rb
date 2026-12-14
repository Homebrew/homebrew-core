class Cookcli < Formula
  desc "CLI-tool for cooking recipes formated using Cooklang"
  homepage "https://cooklang.org"
  url "https://github.com/cooklang/cookcli/archive/refs/tags/v0.43.0.tar.gz"
  sha256 "4522b58f0e92835c1b9eba274ec027a27e33f45c0da941504d47fa94f303f5f2"
  license "MIT"
  head "https://github.com/cooklang/cookcli.git", branch: "main"

  bottle do
    manifest_sha256 "e401c3f424d71d431fd4427941e293cec74fda8ce21e12a40fc78ff74cc06843"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3a50f5f5e4d1dbb4758ffd4187fac1654f58bfa7ecf3b4fb0711a77ea3e455a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e05cb0b6a8a74e3b58f9e0219b6fdbb5fc880ecd3e932ec5b7623919ce1babba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "679e9a6fc2e4b11bd6ac5dac42136fa3cca627ade2041ed3cb24035e357db10f"
    sha256 cellar: :any,                 arm64_linux:       "7e9cb54a06f7aa96da90d22dfec15bdcb33895f386be6bfd0f457c5e303d2b35"
    sha256 cellar: :any,                 x86_64_linux:      "4dab5c5762a38d562203226cfe0a87a17f967da4d7afa96afa80d0ee11ae53d4"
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
