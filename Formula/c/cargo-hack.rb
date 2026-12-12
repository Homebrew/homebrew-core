class CargoHack < Formula
  desc "Cargo subcommand to provide options for testing and continuous integration"
  homepage "https://github.com/taiki-e/cargo-hack"
  url "https://static.crates.io/crates/cargo-hack/cargo-hack-0.6.48.crate"
  sha256 "82fac07f6039638c93bddca10f08cc686e03d03611f4c59066a1feea1e45d390"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/taiki-e/cargo-hack.git", branch: "main"

  bottle do
    manifest_sha256 "4897e02968503d825cf0c1516c8aaa52f80db6f1dfd841e4e324ff087e191dca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78bb2d2dca03e631cd19277793eb6a8ac9278d54a517820f0ef8a9977ac9e92e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecee3e125b616578a75c15ddafce4e7d366c3d08b99bcf7ab5d704045cc006db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2dc409aea59ac0757b367a6b442d78f76df403cfa878367f9d1f0d82c325f0b3"
    sha256 cellar: :any,                 arm64_linux:       "d42f2a91e1cd2fb1c627b210158fb14dc394dc659124826261f2f991f255d85d"
    sha256 cellar: :any,                 x86_64_linux:      "26841f604d63c48b1f2d038424b8e7f21726ac0e296c237ca9b05eaea7eb7845"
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
