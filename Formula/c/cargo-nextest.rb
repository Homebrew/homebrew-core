class CargoNextest < Formula
  desc "Next-generation test runner for Rust"
  homepage "https://nexte.st"
  url "https://github.com/nextest-rs/nextest/archive/refs/tags/cargo-nextest-0.9.154.tar.gz"
  sha256 "a28b89f691c23ad41b0181598be87863878dc1b2be4a8e24716abbe39c6e6205"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^cargo-nextest[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "802a1a550490668ffa3f1d87923a19c9239ee25917ae57063d66b643edade523"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d304b0e6eb1a66021a8fd9e5bc9f1f8f9b5388f76374f54f64c171621f0e3106"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b28081193f2a461bae4d01822342b440240e5d1ed9d80409cfd53506b0fa80c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "522e8c24135928b800bba4aa6d7aeb7271851521f6b31bf20203e92539908f50"
    sha256 cellar: :any,                 arm64_linux:       "d8dfb66721d7a4d83ad27e20968fe9f1dc09f5a6e137fc6e83508c01eff8fcf9"
    sha256 cellar: :any,                 x86_64_linux:      "dff9120cf9aeb5f5733a58a4848ea398c64dd760904c53acde386fca75d8dbc3"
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
