class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.4.4.tgz"
  sha256 "855a05407ecf2a0a017274e8eba81c1adf692e1fe164a3f1b701ab128b0b39b4"
  license "MIT"

  bottle do
    manifest_sha256 "78b0f3fdb6ef410bbfcf8939240cfb5924236a53f355128cc9b832ddb5fa9e05"
    sha256 cellar: :any_skip_relocation, all: "76ad0fa3a60d649a5f37742468b310711495790cb803521c67521dd0ef91b292"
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
