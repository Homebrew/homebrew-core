class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.39.0.tar.gz"
  sha256 "95a8a6013b31aa228d4e4b1969c4ed86f6cb4ddf86f963749e73cb88f4f2d95c"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5fb296362066b24b97763c4dc9315a8aee0187543b3648ec0f7e40137705f338"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0f676d7d252730dd5430b9a2cff823e8fe22c6a3c18b3e61deca921478306a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "31742af108ba1ffd0685487851baed1bf9ed676c3318aa323192768b861f9183"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19996da2a8fcb055a36f5fc73981690d7d263d7857c3d9f54132595c3036aa59"
    sha256 cellar: :any,                 arm64_linux:       "00c63e561656fe853498b0825159837990c83e7fbee898928211d6b41a494262"
    sha256 cellar: :any,                 x86_64_linux:      "020b5c28eb807d0acda995a5dc9099d24ee14b4dde6b57f6bf7d557f78cec919"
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
