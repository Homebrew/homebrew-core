class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.38.2.tar.gz"
  sha256 "573f58495a9a34b55bf5f7ab49f545bccdcc4aecde817abbc4583b1a58fb52a8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9fb894d9c105c42304ea609b7832376c657a125188e2cf3deeb629520cb7dd5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be2de4efad2ab8451163c53851a92d5d71be339465823390dab8b4884f5e922e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41166ca1c703dbfbb2e51dd70f966e1e83fe4fc30f51d0b6158696cf37dba5ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9f6655838ecc5de682afcc08acb37a7b9b0eedbc9ea84f608ba79876ea64b44"
    sha256 cellar: :any,                 arm64_linux:       "dc942d9d1f12cfd338998ab3c4859eab77a040cde5dd8eddefaa5e6be7559ec3"
    sha256 cellar: :any,                 x86_64_linux:      "ba8a2d041842d6fb6d11486a0f39c81d5c445806a44e735af7accc525b6c3666"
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
