class EslintD < Formula
  desc "Speed up eslint to accelerate your development workflow"
  homepage "https://github.com/mantoni/eslint_d.js"
  url "https://registry.npmjs.org/eslint_d/-/eslint_d-15.1.2.tgz"
  sha256 "7886f3d08c71b76a146e51fbf2de2857a4db7d6efc844e2360f7cf47a11c103a"
  license "MIT"

  bottle do
    manifest_sha256 "9c9cd00d8183c0ad25e473151aa857f6dbf6c089b7489f79186e0af2fd603403"
    sha256 cellar: :any_skip_relocation, all: "881d6c16fd1e0bc01fe289957491ca752331a20f795ae09b9508a5fca8f4eec8"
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
