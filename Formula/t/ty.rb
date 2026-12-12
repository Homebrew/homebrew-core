class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/3a/3f/e5348491139b71df5383b220ab11980edecd9c833cd81c65bc964f46f5b7/ty-1.4.0.tar.gz"
  sha256 "7e738ecdbb2de185d18b42d3ee615d8d9d3b2df321d2339d6f701516cc593731"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "4a4354cf3ab986c515cfb7a042d8514ae3c871bd1bdfde2a8f510cb3aec1f418"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee3e200f387e1da4137dc61e09192d979faa2a2f48f5ca58230ae090bcb8f7a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1536d32e571c069c0983d7f70cf946cec363842992d760585a36b491ae580131"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be53a40418089debd35594eebb266f1df11ad905facb81b1416b659603a15d77"
    sha256 cellar: :any,                 arm64_linux:       "dd3f8dd917f8e92d1b57be9660d9955c0c174bbb57b6794e1e6b19aa0dc40ca4"
    sha256 cellar: :any,                 x86_64_linux:      "d5a855f9d2b70a48379169cd667c3e674666db500c1fe905cdfb1e35e120c753"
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
