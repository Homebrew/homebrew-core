class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/7f/83/0d4323fb0db14d3bc85aea9f0cc64be800a669c1945a60eeea5d00464104/ty-1.3.0.tar.gz"
  sha256 "3d623e17951f882b279317e4b55b81b04f30b1e0a291edb1f253273e694c2179"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "bde8dbd96437c65d837b07c6d89d4753bbfe93518a8b15a847703a79876f641b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d7f547207b2f3d0cb9ba761af47a366223670dbba5cba90fe1b0325c67587b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a4b0950e4767ed60fae99349906d5b62e030ffb676190b0b8ebe09f170970d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1309036a80cef3db0c76e7e120e39c535f0fe57a3470f902d2debfe05d7719da"
    sha256 cellar: :any,                 arm64_linux:       "b7b2745128c09c068d1191dadda78c5743941358d7589c767c8773056e908aa4"
    sha256 cellar: :any,                 x86_64_linux:      "1f29de694984b630b3d52666fb99ce36f048d3f9d2253d35d3556208657dba27"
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
