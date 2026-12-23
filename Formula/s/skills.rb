class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.12.2.tgz"
  sha256 "36871b01fd75c733250bab6741e575e3afd9f19dbbb3c1cc398eaeff475e72ec"
  license "MIT"

  bottle do
    manifest_sha256 "8b22c808042de5141b3629a20e4f34b0a0c0233ac0b5cee4bb2b9e569c52d321"
    sha256 cellar: :any_skip_relocation, all: "1a437de6e79bae08b584caec7e6835bcd764d5809e53b41bf02e0a2e4099f402"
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
