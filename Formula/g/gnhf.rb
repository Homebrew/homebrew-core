class Gnhf < Formula
  desc "Autonomous agent orchestrator for long-running coding tasks"
  homepage "https://github.com/kunchenguid/gnhf"
  url "https://registry.npmjs.org/gnhf/-/gnhf-0.1.55.tgz"
  sha256 "cae9d963c0cae67492b5c8defee050c2424b4ba692387a06b06476808ae501a1"
  license "MIT"

  bottle do
    manifest_sha256 "3ce1f1849c8d92e32598b2bb9d87dd57e6a5f0d86c116cfbed2b68b33796d23a"
    sha256 cellar: :any_skip_relocation, all: "67c73974151cc91419c88cfd0b2fa02679a7153827354cafe2816fdff9c02a52"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gnhf --version")

    output = shell_output("#{bin}/gnhf --current-branch 2>&1", 1)
    assert_match "gnhf: This command must be run inside a Git repository", output
  end
end
