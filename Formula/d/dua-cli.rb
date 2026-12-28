class DuaCli < Formula
  desc "View disk space usage and delete unwanted data, fast"
  homepage "https://lib.rs/crates/dua-cli"
  url "https://github.com/Byron/dua-cli/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "d7ad7bb2c70ce81ec4758e1076c27a33fce0ceaf3cc03278f821572cd2763c34"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f4c8c9193de93adaa1c821da20e4ff1502d386c2026ab14ef816969338858abd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb8955568d1ba1dd3199e89a51bd80ba652fb5f961922778bb3b82b9ab2439d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "277071c9dd2fa39e4689f26a5d115f5965f59b3f3adc9d2d1f92d29aec40eb13"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9bad92d38eab2af52989c5eb26316bd60f877e71a7ce478b9e2d6f60f458a9c1"
    sha256 cellar: :any,                 arm64_linux:       "1e209b95257950c075287241fb40f87f8eb9995eb0f1aeb5bc9e2079b0fd67c2"
    sha256 cellar: :any,                 x86_64_linux:      "fb6f5e110ef827929e35438c98fc48df809e3ef6b238cf8a0df10df37ef8ba2e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"dua", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    # Test that usage is correct for these 2 files.
    (testpath/"empty.txt").write("")
    (testpath/"file.txt").write("01")

    expected = %r{
      \s*0\s*B\s*#{testpath}/empty.txt\n
      \s*2\s*B\s*#{testpath}/file.txt\n
      \s*2\s*B\s*total\n
    }x
    assert_match expected, shell_output("#{bin}/dua -A #{testpath}/*.txt")
  end
end
