class Typstyle < Formula
  desc "Beautiful and reliable typst code formatter"
  homepage "https://typstyle-rs.github.io/typstyle/"
  url "https://github.com/typstyle-rs/typstyle/archive/refs/tags/v0.15.4.tar.gz"
  sha256 "80a5e7f1042bdd6fd4c4979c34ade7ce547a6b25dbd97273291358b91f0d9b55"
  license "Apache-2.0"
  head "https://github.com/typstyle-rs/typstyle.git", branch: "master"

  bottle do
    manifest_sha256 "b5ad96cbab2ddcd355d460c0c6b49563eb952ad057b2ea43ad3a9f2ee8e8c55f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34ba66b3235ddfe85513abed32c220b2c7a666a46f087293c5a075487a1be15f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f3dee09ecdcc7b3569581da275c71e34c15fc55abdce82c46ac2e77d20e4e74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6172925461486e7e82665e3f46df78b4e5f8b636a2bbeeeaab4bf6a7c070e282"
    sha256 cellar: :any,                 arm64_linux:       "1ec4e688644a758610c859336dc891dfb894fdc3bf1ffa80f7ccd67fccac764b"
    sha256 cellar: :any,                 x86_64_linux:      "c385a01d87a71f678d3fa93a41c8fbf1e8f8da77a48e51c6eb97f03c171497ec"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/typstyle")

    generate_completions_from_executable(bin/"typstyle", "completions")
  end

  test do
    (testpath/"Hello.typ").write("Hello World!")
    system bin/"typstyle", "Hello.typ"

    assert_match version.to_s, shell_output("#{bin}/typstyle --version")
  end
end
