class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/50/5b/57709fc6791e4498e5882107c0d072d62f439ecbe7c6a17e709dca113760/ty-0.0.115.tar.gz"
  sha256 "e05913fd5c226c127f624821f66ca594a2cde0ad5c559d680496e4a6db1bb564"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "f960b76e048dd5678ff9616472c5ae6c5f866892aed5fe0becb89926a1fbe691"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23c011bb60f472aefff584729139edfa9da339d28131ae4ed3e300e24a7bb470"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66fe7734eb17f352d4fce519229402b654693a37a8145252b8d929648d7ed685"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9aef030179807673632c3a961db82627578e76b723e672d91a8e977a3da09dd6"
    sha256 cellar: :any,                 arm64_linux:       "f87a9c1404823740570ba7d26d99c2668321237fcc7e0fcdfb64371453b80922"
    sha256 cellar: :any,                 x86_64_linux:      "87d3e5bb8aae76158b1b9d0f1f12e611ae17ad30123c6f71564ad5cd0c6146a5"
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
