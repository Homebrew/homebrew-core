class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/d2/4b/7138e0209e6fe108391f05438629db277694ae855ce06e38af139a24bb1f/ty-0.0.113.tar.gz"
  sha256 "d751c2314a497ff506947908e218a0adbdcb3c560e2783dcd7458660a88d3261"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "46dcc093edd0d76a7ac876123f07e7f0f6210439dd396ef9b327472a8aab6ebb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "45014043beca28400e78e55e14524051b57a64ca253b7661bfa01774a66f3bab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ccd8e7bdaa180cd1009aefa4818de8adb3bd83eb87843931b4a00cab4fd841cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea15b92767e6f60256bac65ff8ea0222920622ef5d40ce25b7210e2d89229d65"
    sha256 cellar: :any,                 arm64_linux:       "88ee0ed8e19b5053254b62d33176a408a4c33992591ad05927b4c70ad4a5362f"
    sha256 cellar: :any,                 x86_64_linux:      "5fd56965479ba10c206be63ba8847b2d8f26efd0c5e17f6851ff6d1037768a59"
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
