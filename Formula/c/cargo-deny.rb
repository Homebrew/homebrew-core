class CargoDeny < Formula
  desc "Cargo plugin for linting your dependencies"
  homepage "https://github.com/EmbarkStudios/cargo-deny"
  url "https://github.com/EmbarkStudios/cargo-deny/archive/refs/tags/0.22.3.tar.gz"
  sha256 "74d762e76b79d1d09250ae21f85a0461c2904c0de9558e13400c55dc843c9276"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/EmbarkStudios/cargo-deny.git", branch: "main"

  bottle do
    manifest_sha256 "d1e576fdc2cb3baefb58a16783b8d5ee5bc2687166a451e15cd627774692cb60"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eccb0c2d21c1c4113e2c3eb7ea77ca83273756270b914fd1434217e3e4c9e6f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27301258f36ead0caa8bd25afad8ca94334e03794bd782cb0b2017d412a12feb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a14385c5af92b46a2037ecdf506d7bcc64a91acd8c32d1d4557036ebd73dd17"
    sha256 cellar: :any,                 arm64_linux:       "d410edda870a566b271dd5192d641775dd45656c366c10d1f772dca94f6da865"
    sha256 cellar: :any,                 x86_64_linux:      "6cf3c26395180e4066840188cc383303dc3589909c0fb106936b8fe4a44c40c1"
  end

  depends_on "pkgconf" => :build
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

      output = shell_output("cargo deny check 2>&1", 4)
      assert_match "advisories ok, bans ok, licenses FAILED, sources ok", output
    end
  end
end
