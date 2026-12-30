class Skills < Formula
  desc "Open agent skills ecosystem"
  homepage "https://skills.sh"
  url "https://registry.npmjs.org/skills/-/skills-1.13.1.tgz"
  sha256 "b18818a543e48f9c6beb51e9417335cbefb2e4ba268bd7ceacf7fe0d3848a554"
  license "MIT"

  bottle do
    manifest_sha256 "04ed380350f07ef4a49fd82f238b2ea24a9411599f5295872438b6adad71d7dd"
    sha256 cellar: :any_skip_relocation, all: "16e0dbd57c4bd64b71379b01ad9f623cec79192d731de47ea92971a03508469d"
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
