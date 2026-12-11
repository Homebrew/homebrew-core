class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.10.1.tgz"
  sha256 "0b8fe0665d273a8c8a286371ed5281adfcb7f53103c385027ee77c9a9ef5fee1"
  license "MIT"

  bottle do
    manifest_sha256 "0db51e21def5f2a7065f1d098205843e49474013fa04a62b78c889ca777db663"
    sha256 cellar: :any_skip_relocation, all: "eb385921787a9feb6cc156bc4c01d8c0f710e1a9bba96e663b36bd0d5fe4ecfd"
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
