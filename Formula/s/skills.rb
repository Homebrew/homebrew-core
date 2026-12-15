class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.11.0.tgz"
  sha256 "57bf321648ffa65500fcb6e14bcdc5a3ca19316b7e4d2a000aa2ee8ab77d2509"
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
