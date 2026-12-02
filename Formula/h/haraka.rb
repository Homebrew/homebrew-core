class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.4.3.tgz"
  sha256 "789bb0c27b30627e235ff8314b42a43a15f7939fd0ba765fbcd25435e1ba1b5a"
  license "MIT"

  bottle do
    manifest_sha256 "4d992f9366ce7fc546cab54bf692b34e0e65ef1c81c3576c2b3fcc1647dc684a"
    sha256 cellar: :any_skip_relocation, all: "73e9f301f0ed3a4ebd6cc594f5aecc9148f0b6e3142e9802b24c955951d55669"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haraka --version")

    system bin/"haraka", "--install", testpath/"config"
    assert_path_exists testpath/"config/README"

    output = shell_output("#{bin}/haraka --list")
    assert_match "plugins/auth", output
  end
end
