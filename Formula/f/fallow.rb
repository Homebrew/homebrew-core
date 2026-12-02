class Fallow < Formula
  desc "Codebase intelligence for TypeScript and JavaScript"
  homepage "https://docs.fallow.tools"
  url "https://github.com/fallow-rs/fallow/archive/refs/tags/v3.52.0.tar.gz"
  sha256 "ff51296b99812ab50835b1db0770978389c5a1410fdb748eb1d17d8589b6f847"
  license "MIT"
  head "https://github.com/fallow-rs/fallow.git", branch: "main"

  bottle do
    manifest_sha256 "49ce5cd277346c1032c57379280b56841216481b663c7fd1c3ad46305460d55d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d817d70e668eccd9491227a744dc416c760db00bcee1a63bf6ed597fb39f0c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b7899a7e396d325247b8c97daba443e5c7274e79b06e6bd128ccf5bca692a19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "004c1bf79103e24d0f55d7ccc1dcd29fe9c0129786a0a5a04dd5dea1459f32dc"
    sha256 cellar: :any,                 arm64_linux:       "74d964dfbcbf4d623f09171d6e4f9ea18da4abcfd6f8ada98c578ecec5a7b564"
    sha256 cellar: :any,                 x86_64_linux:      "2cf7cdca4e395968dd30345632a419af708c523c3b76797a2632d5bf6d527f2f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "tools/similar-code-sidecar/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    system "cargo", "install", *std_cargo_args(path: "tools/similar-code-sidecar")
  end

  test do
    (testpath/"package.json").write <<~JSON
      {
        "scripts": {
          "start": "node src/index.js"
        },
        "dependencies": {}
      }
    JSON

    (testpath/"node_modules").mkpath
    (testpath/"src").mkpath
    (testpath/"src/index.js").write <<~JS
      export const used = 1;
      console.log(used);
    JS
    (testpath/"src/unused.js").write <<~JS
      export const unused = 1;
    JS

    system "git", "init", "-q"

    output = JSON.parse(shell_output("#{bin}/fallow --format json --quiet --no-cache"))
    assert_equal 1, output.dig("check", "summary", "unused_files")
    assert_kind_of Hash, output.fetch("dupes")
    assert_kind_of Numeric, output.dig("health", "vital_signs", "dead_file_pct")
    assert_match version.to_s, shell_output("#{bin}/fallow --version")

    status = JSON.parse(shell_output("#{bin}/fallow similar-code status --format json"))
    assert_equal version.to_s, status.fetch("companion_version")
  end
end
