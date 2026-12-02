class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/e6/e9/d4d4e729d3a30ed05d6736dd64496ed73a1bbac0fef2cc33b6a469fbfdb3/ty-1.0.0.tar.gz"
  sha256 "f44c2c8febc10a3ef0a6afddf694ded0d7a6ce07f5a8f586ba6989cfba9cfc40"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "1d0746fa4edceaa3095738879dc56d58598eb38d7e2bf9a064e3e47c76af34a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f08ba91146bdbaccae338f38d5f62f8b9f9386fb9c718717ef86d0155da5f02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e1ca5589e1121ca9cb7cf71b7d6dab06b70f44e3bcf05436256e65374414cc37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f6e5188c75d1a7157392f976d9367ff60c16438dd4557024de488d39db592cf"
    sha256 cellar: :any,                 arm64_linux:       "16ac61d5dc877863a55613a33f1ae4a447399471bb2cc9d7b091fe21d31eb393"
    sha256 cellar: :any,                 x86_64_linux:      "e29babce5b8d8f8c292ecb3e0977769d7b4cc33a7c79792237c3c55956b0d717"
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
