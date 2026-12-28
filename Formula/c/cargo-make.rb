class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.37.26.tar.gz"
  sha256 "2d181fd5c7c365c1d7a516dae134abe60a229126cceb3bdaedbedfcddaa5f968"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b159ca8dd895e17021bbb9c4194b39f662ad6a2aaff65b73bd8f8a1e3e526174"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d69e6bc502775d74a702aa42a6580e14243f895844cc500c0c2fcf2d7dcb7a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d76acb0441062e22a319ff5087af54e7ee74ad5c779f398fcf5d2fe3afa61def"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02be2141058de9fa9e2866eeee7af517e8d149c7585d4c91f6c92ad65bfb962f"
    sha256 cellar: :any,                 arm64_linux:       "2d9a13f299108c344e05a2c0e9d5bcf06d1022761cfa1a958c963483752a36f2"
    sha256 cellar: :any,                 x86_64_linux:      "b2284e5b65bca0de55830187a1ffa5dfcb1fc91721adb20e785610a712b57a0c"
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
