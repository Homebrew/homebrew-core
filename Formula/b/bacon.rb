class Bacon < Formula
  desc "Background rust code check"
  homepage "https://dystroy.org/bacon/"
  url "https://github.com/Canop/bacon/archive/refs/tags/v3.27.0.tar.gz"
  sha256 "399bab77910997682e0753398372e2b4158e93c9fd9ecfdefa6ff214a013d66c"
  license "AGPL-3.0-or-later"
  head "https://github.com/Canop/bacon.git", branch: "main"

  bottle do
    manifest_sha256 "2f066efbbd95e10e03bd13eee8bcc1e7061180677ff394d2560bdbd9616e5ec6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ecd98a16b8a66a1eae12d96fc19fa19c1f31674be42307165cea04a3e54e2fa0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe4359c409f4673b89175208cdb78d92e55a569b43cf93b7b95e797839cefc57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eac66b6436378f15f4dc921851b93a5bf837238a35b1daaab6f8fcf3bea99cd0"
    sha256 cellar: :any,                 arm64_linux:       "a81206ca3a273400067bf02c7c5b5d46d271b742d3d0ce98ef60b0967587f051"
    sha256 cellar: :any,                 x86_64_linux:      "fc86177fa7f5b15fae44c0003d4307ed3bbe3c2e8aa328b7d866c5c5d0e144c2"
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
    generate_completions_from_executable(bin/"bacon", shell_parameter_format: :clap)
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
        license = "MIT"
      TOML

      system bin/"bacon", "--init"
      assert_match "[jobs.check]", (crate/"bacon.toml").read
    end

    output = shell_output("#{bin}/bacon --version")
    assert_match version.to_s, output
  end
end
