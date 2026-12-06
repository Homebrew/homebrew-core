class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/71/9e/a903fa1846395c643f101398bdb73b4efbee5f7480c3333c45f8f2236de9/ty-1.2.0.tar.gz"
  sha256 "d61897ac30eb93be3e5bf70a3f51f96a07e0fedfd500a39eae50d578e8a92b16"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "2e74cff334ee2b657025e8d90e62a18965ba9a00f1c3309ef7c8a809e26ebf50"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d899aad3d8c42a30a81eab8deb3833221d2798781392a47aef485718c08181ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5db2e37b56ab40bb15e825385c24894a85b1444275497bade3e40164373666f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b841777a3a79d949543542ace519dc1ed825450a62c62825daea2999ee975690"
    sha256 cellar: :any,                 arm64_linux:       "44a5c91f5ed83d8001f6dedca71c021e3fa8d9ef30dca178b4d63c9e5ad9203a"
    sha256 cellar: :any,                 x86_64_linux:      "a5b0b0d133a7c1b260ae6b296fdedf96d43825642acb5e62d08efa2ffdceec2a"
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
