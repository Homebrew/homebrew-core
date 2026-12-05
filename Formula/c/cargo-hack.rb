class CargoHack < Formula
  desc "Cargo subcommand to provide options for testing and continuous integration"
  homepage "https://github.com/taiki-e/cargo-hack"
  url "https://static.crates.io/crates/cargo-hack/cargo-hack-0.6.47.crate"
  sha256 "6d4efbb42fc68b98a6e71adc08945c55f9c2f1ed469cd935b4494f78967a17e8"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/taiki-e/cargo-hack.git", branch: "main"

  bottle do
    manifest_sha256 "6d6903a583e47902cb746e518f2343d0a7f17efa7c2edd81906b806d604d3dd1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "68e2646cb1a96c74cdefdd4a4e2e730725e179c32e28dd1f76c93ff9aa74d27c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc0df840cc737747dd7624a0ed5690130dc177f286a2dd42bc0f6f04bbb66f47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ff981e814cb90205a241ac132b79360c40f05ea58a3d1a51a84644fc28f053f"
    sha256 cellar: :any,                 arm64_linux:       "f49505843fe32e8d9fc7d69392d33a38a2d4106b92ed3afe1eec5c674c7198bc"
    sha256 cellar: :any,                 x86_64_linux:      "71aed99f6390035ec1ec96be40cab2c0ad3b4765c8eb2df52cfc58eb657d292d"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test

  # The test downloads the beta toolchain using rustup.
  allow_network_access! :test

  def fetch
    system "cargo", "generate-lockfile" if build.head?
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
      name = "hello_world"
      version = "0.1.0"
      edition = "2021"

      [features]
      homebrew_fail = []
    TOML
    (testpath/"src").mkpath
    (testpath/"src/main.rs").write <<~RUST
      #[cfg(feature = "homebrew_fail")]
      compile_error!("HOMEBREW_CARGO_HACK_FEATURE_ENUMERATION");

      fn main() {}
    RUST

    system "cargo", "hack", "check"
    assert_match "HOMEBREW_CARGO_HACK_FEATURE_ENUMERATION",
                 shell_output("cargo hack check --each-feature 2>&1", 1)
  end
end
