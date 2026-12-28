class CargoChef < Formula
  desc "Cargo subcommand to speed up Rust Docker builds using Docker layer caching"
  homepage "https://github.com/LukeMathWalker/cargo-chef"
  url "https://github.com/LukeMathWalker/cargo-chef/archive/refs/tags/v0.1.79.tar.gz"
  sha256 "61096f71ddb0318a0001addd1a221ce532d7d0ae99e03aa4f817a24b42cc07e7"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "ba3e85ca0e7f31305163b2ff64ee436d2559ebd4eccbf29e3d34e5b3cf9f3e84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0b9fd0c86d9e86a75f7e25adf3c294592ae8b33031fa66cc9ea1a74cae9392e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d60d69361162672fdd882ecb914ef83b66e8579d637960138a5dc1c0e1ef1c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b9421647639393b73f7585ed841daa1ca2e54770e1c1eccc5684f6a82a57f9f9"
    sha256 cellar: :any,                 arm64_linux:       "938ab91479e50f8cc57d2cd6b5d087c1c168e8fc8afb8e957c344ea1b5f39c5e"
    sha256 cellar: :any,                 x86_64_linux:      "70526e5b421a4496242b549c94c61fcde3f9e141a8ffc356a5195b74d2fa7fcc"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "test_project"
      version = "0.1.0"
      edition = "2021"
    TOML

    (testpath/"src/main.rs").write <<~RUST
      fn main() {
        println!("Hello BrewTestBot!");
      }
    RUST

    recipe_file = testpath/"recipe.json"
    system bin/"cargo-chef", "chef", "prepare", "--recipe-path", recipe_file
    assert_equal "Cargo.toml", JSON.parse(recipe_file.read)["skeleton"]["manifests"].first["relative_path"]

    assert_match "cargo-chef #{version}", shell_output("#{bin}/cargo-chef --version")
  end
end
