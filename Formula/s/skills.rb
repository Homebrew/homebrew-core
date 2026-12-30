class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.13.0.tgz"
  sha256 "3f3c83f724a8fb27df194d8ada9d4ff45126a161356531e4446a17f6eb6364b9"
  license "MIT"

  bottle do
    manifest_sha256 "3886b2cf55ab66afaa432edcc82dbff751ec5d49d35e65566a5921853b158ad0"
    sha256 cellar: :any_skip_relocation, all: "376eb56781fe0d3fb7d8a15b66def95a7eba0ee4cd3beff56a34553e67ab3117"
  end

  depends_on "node"

  allow_network_access! :build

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
