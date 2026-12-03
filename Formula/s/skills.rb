class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.10.0.tgz"
  sha256 "4dfcd0ce3833d318e95330ff7d587746a71a8f35bd23a490635c956ce01e7c84"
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
