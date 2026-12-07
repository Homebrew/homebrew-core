class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.1.tgz"
  sha256 "3e5c44b524b1586e7d4cdd69a85a4edb1dd97ed7ff2a827108d757ccc93ba027"
  license "MIT"

  bottle do
    manifest_sha256 "e706afadddf3cc6e4223f09c1426551ed3c71f4918881446a8e36ff8293580fd"
    sha256 cellar: :any_skip_relocation, all: "2c8ebba3cdf9a4faae519506889fe1de9f7fdff7d94fe30945efba92c636fb6a"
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
