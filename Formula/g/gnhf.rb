class Gnhf < Formula
  desc "Autonomous agent orchestrator for long-running coding tasks"
  homepage "https://github.com/kunchenguid/gnhf"
  url "https://registry.npmjs.org/gnhf/-/gnhf-0.1.54.tgz"
  sha256 "f10e01da1438ea07e1908a5252c452f6f4e36d987524fd2d87abbd558dc6a9ec"
  license "MIT"

  bottle do
    manifest_sha256 "9d4ea538fd48e8ca6f6562cf5194d761d28d6fad518e6c5937407ce227ed5c08"
    sha256 cellar: :any_skip_relocation, all: "66f9ba8533b923611b231a8d2f9a400effa88a3390cad1ae010a561053a798de"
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
