class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.38.0.tar.gz"
  sha256 "2187599882e0efc8937d31d49ae91756293ef0701f509bf3b08a767815a258a3"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "810742eb55491a3ea43d25851a7c16f26f176e3865523e85fcba426a29281a2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3be24dd96e17755a252901100e96a45cf044974d9ef840104f29a7c18c5209b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6fa08dda4cb19bf7282873a23e5d5bfae456ff1d1664ae98aa5648fdc769a129"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9592861a49bf7c2c37fa664fe65d3a87169632755c50679df102c43ae11a3b02"
    sha256 cellar: :any,                 arm64_linux:       "8c057b75985c073d9e88d1321a27bf49c5f242f0b6b58cc62be4af806fd1f898"
    sha256 cellar: :any,                 x86_64_linux:      "5ce391157fb7a44b12e57108d4d749a6d6b9af0dc5d0e57d1eecfe03c9dea00d"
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
