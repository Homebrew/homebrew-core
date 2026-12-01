class Ty < Formula
  desc "Extremely fast Python type checker, written in Rust"
  homepage "https://docs.astral.sh/ty/"
  url "https://files.pythonhosted.org/packages/cc/05/9fbfdda77442ea08d5afafe71574d77405f75e559500748c786c65130896/ty-0.0.114.tar.gz"
  sha256 "0d97342cbd1a569bcdc488d5c84712080000759a6d50c0a2dfe16ad6093aa82c"
  license "MIT"
  head "https://github.com/astral-sh/ty.git", branch: "main"

  bottle do
    manifest_sha256 "770c149a6876e54d2e4d1672ea4d2330d1deffbd97f6a89906607a8d85165c88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03baaa201f376d00cffe3a944c7b16a8505a6f39b670d87cb7ad282153a649e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec2c7f31fa9093ad3ff7d4282036b9ab6286e3c067f20bda6b613c5d30533f2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3435973ef5b27c8a5d07a50d4f7ad8e7895e6af0708b8542b7f5bfe70c3a8e49"
    sha256 cellar: :any,                 arm64_linux:       "2a9cb2962bfcb93e805b18173aabe81cbf1b51054da98be019ccdb03daa259e8"
    sha256 cellar: :any,                 x86_64_linux:      "57ba215a56f412d954a3116116eca9b4b52aea966e3e94b3ce001e1d1c6110e1"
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
