class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.11.0.tgz"
  sha256 "57bf321648ffa65500fcb6e14bcdc5a3ca19316b7e4d2a000aa2ee8ab77d2509"
  license "MIT"

  bottle do
    manifest_sha256 "86eb649efa62ec2b347ca1be4d82a0735fc4c8e294826d69a9f40fd3593e9e39"
    sha256 cellar: :any_skip_relocation, all: "c42ff40a5aad7ba873939083cb07c8836fe01543226e8bb1083d97f833a7ea50"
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
