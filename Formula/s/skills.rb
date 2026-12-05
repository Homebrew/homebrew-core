class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.10.1.tgz"
  sha256 "0b8fe0665d273a8c8a286371ed5281adfcb7f53103c385027ee77c9a9ef5fee1"
  license "MIT"

  bottle do
    manifest_sha256 "9fecff93941370a106bba36f588fa452b637fd2368658a550b6bf2558b5a6c0a"
    sha256 cellar: :any_skip_relocation, all: "e27f222dec083a9dbadd1ed90383eac117288b837732d97b498787971314bf04"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skills --version")
    assert_match "No project skills found", shell_output("#{bin}/skills list")
    system bin/"skills", "init", "test-skill"
    assert_path_exists testpath/"test-skill/SKILL.md"
  end
end
