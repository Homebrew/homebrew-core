class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.38.3.tar.gz"
  sha256 "0ca3171df8d40c2df84e26bf4f9bea69127b6245160f3ab5027305c1bcd38514"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d82652718b8350df9c35cd2e07cb3bd7a180511eb37afe8b1979e3c4caf46fc8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e1e6d1ac0711eaebc8446f7e6076d30d43cba5a0f3f0c7ead060d45fe41e31e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c16f2b724df7dff2c0300ce89df2669033577218179abf3253f9cdfbb8f1068"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "65dce1cb4874c8459c16744fab81b7fd7e8cfe03aca6ffbc9c8d732bf6bcf487"
    sha256 cellar: :any,                 arm64_linux:       "6e4705813025ab2c805b46bbcec47bad9d547dddceb0d89832573ca129f7d014"
    sha256 cellar: :any,                 x86_64_linux:      "393739fb237d29987d7e42262185c80bfd156fc74d42a37961b22eeda51a37d3"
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

    text = "it's working!"
    (testpath/"Makefile.toml").write <<~TOML
      [tasks.is_working]
      command = "echo"
      args = ["#{text}"]
    TOML

    assert_match text, shell_output("cargo make is_working")
    assert_match text, shell_output("#{bin}/cargo-make make is_working")
    assert_match text, shell_output("#{bin}/makers is_working")
  end
end
