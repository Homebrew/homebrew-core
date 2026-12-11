class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://registry.npmjs.org/oxfmt/-/oxfmt-0.82.0.tgz"
  sha256 "234d4dc46ae015087d69b84e66ade0a0559ad1810b2198b569968b22a0bc6f5d"
  license "MIT"

  bottle do
    manifest_sha256 "107ca22fd8dd038cc304a93ea119d83db709ffa84de4bc56fa7d438b66dd8135"
    sha256 cellar: :any,                 arm64_golden_gate: "54771b7134ce1626c5dcb05697642eccee9f490d417f8566900b3c6879dd6b80"
    sha256 cellar: :any,                 arm64_tahoe:       "54771b7134ce1626c5dcb05697642eccee9f490d417f8566900b3c6879dd6b80"
    sha256 cellar: :any,                 arm64_sequoia:     "54771b7134ce1626c5dcb05697642eccee9f490d417f8566900b3c6879dd6b80"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c15a0e80d58dfb323f6e9b2f46d147734f2ee454e1fed34dd641c8240b218730"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9975c81a2cdb651857685d9d1989d4fd7aa68c012389e82e8f01edae99e1deb2"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test.js").write("const arr = [1,2];")
    system bin/"oxfmt", "test.js"
    assert_equal "const arr = [1, 2];\n", (testpath/"test.js").read
  end
end
