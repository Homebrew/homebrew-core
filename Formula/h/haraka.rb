class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.0.tgz"
  sha256 "b2da4bc1cdc62f3a3e7d4199efb1eed6cb3697e4d326e180768b0e0798a8be87"
  license "MIT"

  bottle do
    manifest_sha256 "3334a6dcf956d38a8bc45e50a59a3ff1ab1b2155c57e55e7f10b44a34bbbd8fe"
    sha256 cellar: :any_skip_relocation, all: "014be2edbae9a25dc64abdb4cee955cb3a726c0ca7db7fe8ce4a2e66171ee6f3"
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
