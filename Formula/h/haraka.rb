class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.0.tgz"
  sha256 "b2da4bc1cdc62f3a3e7d4199efb1eed6cb3697e4d326e180768b0e0798a8be87"
  license "MIT"

  bottle do
    manifest_sha256 "6a2b1a126e99de550d64b024f0c677027c9d230da22325843bd94c18bd4c5956"
    sha256 cellar: :any_skip_relocation, all: "87a411e2f17c2dc6b64d107376be6c8edb2db861374365ef7c256e5eb9401a6c"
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
