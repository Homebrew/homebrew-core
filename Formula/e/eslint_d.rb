class EslintD < Formula
  desc "Speed up eslint to accelerate your development workflow"
  homepage "https://github.com/mantoni/eslint_d.js"
  url "https://registry.npmjs.org/eslint_d/-/eslint_d-15.1.2.tgz"
  sha256 "7886f3d08c71b76a146e51fbf2de2857a4db7d6efc844e2360f7cf47a11c103a"
  license "MIT"

  bottle do
    manifest_sha256 "756c3aaf887f747a46dab180c2fa42e0a3c7a302152746f4f211fef2a907e543"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88ead057691fcbc646e8874c497515a3a6ddfa79af70d97bf23f5c43621237f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88ead057691fcbc646e8874c497515a3a6ddfa79af70d97bf23f5c43621237f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88ead057691fcbc646e8874c497515a3a6ddfa79af70d97bf23f5c43621237f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c20260f6f14d1e936f46df142d7d3e3868fb4c01740bb2fb5dcf7b17d68440e8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c20260f6f14d1e936f46df142d7d3e3868fb4c01740bb2fb5dcf7b17d68440e8"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  service do
    run [opt_bin/"eslint_d", "start"]
    keep_alive true
    working_dir var/"eslint_d"
    log_path var/"log/eslint_d.log"
    error_log_path var/"log/eslint_d.err.log"
  end

  test do
    output = shell_output("#{bin}/eslint_d status")
    assert_match "eslint_d: Not running", output

    assert_match version.to_s, shell_output("#{bin}/eslint_d --version")
  end
end
