class CargoNextest < Formula
  desc "Next-generation test runner for Rust"
  homepage "https://nexte.st"
  url "https://github.com/nextest-rs/nextest/archive/refs/tags/cargo-nextest-0.9.155.tar.gz"
  sha256 "48e9549c07610870653bd32a2034200998adaf2566a86b2cd4d45869ea72070c"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^cargo-nextest[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4feaadb6c6d04dcb2a1e54fb06283513a52a9a2f45ab12ac23ac0f69edc2c6cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0d056ce2a5781e301c033f5affe8687b6470e366073c889560490eabe1fad75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f5f98e1cf690fc555011ab316bdfe93b02dfd35298484acd5cca0c2dc49e416"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f12af2f9130671b19dcc389caff168cd11b1c09df22e65a68e6f0cfe3cc4aa3"
    sha256 cellar: :any,                 arm64_linux:       "dd38f4146bcaf2d9a34da95ec23db530993c69311b7963bbbff91438c06e3fb8"
    sha256 cellar: :any,                 x86_64_linux:      "64364397a91e66b262993729b0608d0761f488e8d57f9ca4aa10a1da0a63b08f"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test

  # Test downloads a beta Rust toolchain via rustup
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    features = "default-no-update"
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "cargo-nextest", features:)
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    crate = testpath/"demo-crate"
    mkdir crate do
      (crate/"src/main.rs").write <<~RUST
        #[cfg(test)]
        mod tests {
          #[test]
          fn test_it() {
            assert_eq!(1 + 1, 2);
          }
        }
      RUST
      (crate/"Cargo.toml").write <<~TOML
        [package]
        name = "demo-crate"
        version = "0.1.0"
      TOML

      output = shell_output("cargo nextest run 2>&1")
      assert_match "Starting 1 test across 1 binary", output
    end
  end
end
