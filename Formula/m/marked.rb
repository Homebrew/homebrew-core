class Marked < Formula
  desc "Markdown parser and compiler built for speed"
  homepage "https://marked.js.org/"
  url "https://registry.npmjs.org/marked/-/marked-18.4.2.tgz"
  sha256 "87595069257039c0e0930d33d33db2a85dc94fe90035d3ee177832425b99d9df"
  license "MIT"

  bottle do
    manifest_sha256 "889611c8c5dfa5b28ab980204592cfeb5b200256a63ce0d9fc0b87be1e4d473f"
    sha256 cellar: :any_skip_relocation, all: "290052369a4ff00884ac5d394d2fa5505457d2ecd86577906823cd0637dc5e7b"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal "<p>hello <em>world</em></p>", shell_output("#{bin}/marked -s 'hello *world*'").strip
  end
end
