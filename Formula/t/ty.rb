class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/e4/bc/913b087367ee6c4018dbbbee0e34fe9ca26897ee954491e030684e753cb6/ty-1.5.0.tar.gz"
  sha256 "6644192004f8871890e63e7e1e8784830f710439d1e1ed9d7988a36183fe0b0e"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "a5cf1bff81ab0be380c470d5777e7c0141e88abcb65edac97ca320b9295471ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a02c678f4ee4ba2de9831cbd92bb30a9c40d4bfb7b5ed13c59bb8c5f2e195311"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99947ed6fd0f15439eef74cd7d6edb087f26328e39c30230dbbe73abd8f1c8ff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "09de9ae3be9ca95a71cd524111b813310ab584c5558a797339f420b91caf9af8"
    sha256 cellar: :any,                 arm64_linux:       "d0e7670fcebd9df857160770873088e93883027f327784513723313c4ea9a6e9"
    sha256 cellar: :any,                 x86_64_linux:      "fe702aaa723bcf250f10f1a9e17eb99ab2a8b8e58908109a0ee1baca0b6deb62"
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
