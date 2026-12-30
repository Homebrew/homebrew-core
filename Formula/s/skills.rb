class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.13.0.tgz"
  sha256 "3f3c83f724a8fb27df194d8ada9d4ff45126a161356531e4446a17f6eb6364b9"
  license "MIT"

  bottle do
    manifest_sha256 "693e00e75eb0908933e227fd32b0925e0525aac5c229cf29f32e217f3d3fb1bc"
    sha256 cellar: :any_skip_relocation, all: "5757bcb5a0bea47f40739eba1d1627bbce142c30a70ca0eb2f58df2b39f908f8"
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
