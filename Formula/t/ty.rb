class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/69/81/565588d19a3733a3e4a37905ea493deae5eb1b5dca004eecb50ee9eb6f25/ty-1.1.0.tar.gz"
  sha256 "d40e412870628ed0c30db26730a35e0034df10cae6e57a91b955fd431217aead"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "221c53ec143e9755c9cf49a2a66cc4f14c60d6792f7e60e7ccee3859f89a0fd3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "87fa60728290fd742e2c5693426dfde83fca14fc9a914ddfabf781fb96fa2ada"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7428c24853eee8c49eced0cdbfc6b58d1898d15ac4945c359c1a3bf73427ad8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fa020ed2fa01bd5a2cc2d1b5eb317ba1019c0f9301899b661d89482aefd1b823"
    sha256 cellar: :any,                 arm64_linux:       "7566796cf08d6345745fe2180fa219191d26f0c38f10ecbe148cad7ffa7622b2"
    sha256 cellar: :any,                 x86_64_linux:      "9120c926fd88bae0eb1ebdf718baafe80c546277bdb96148ce7752bfcbd2587a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    # The sdist prunes some `ruff` workspace members but ships the full repo
    # Cargo.lock, so `cargo fetch --locked` would refuse to shrink it.
    system "cargo", "fetch", "--target", "host-tuple", "--manifest-path", "ruff/Cargo.toml"
  end

  def install
    ENV["TY_COMMIT_SHORT_HASH"] = tap.user
    ENV["TY_COMMIT_DATE"] = time.strftime("%F")
    system "cargo", "install", *std_cargo_args(path: "ruff/crates/ty")
    generate_completions_from_executable(bin/"ty", "generate-shell-completion")
  end

  test do
    assert_match version.major_minor_patch.to_s, shell_output("#{bin}/ty --version")

    (testpath/"bad.py").write <<~PYTHON
      def f(x: int) -> str:
          return x
    PYTHON

    shell_output("#{bin}/ty check #{testpath} 2>&1", 1)

    (testpath/"good.py").write <<~PYTHON
      def f(x: int) -> str:
          return str(x)
    PYTHON
    system bin/"ty", "check", testpath/"good.py"
  end
end
