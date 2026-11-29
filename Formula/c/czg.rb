class Czg < Formula
  desc "Interactive Commitizen CLI that generate standardized commit messages"
  homepage "https://cz-git.qbb.sh"
  url "https://registry.npmjs.org/czg/-/czg-1.14.1.tgz"
  sha256 "13eb12d5e454426e61d56920c75a537c9510a9eb20e8d6ecb41c757883d28d62"
  license "MIT"

  bottle do
    manifest_sha256 "5044b2979dc50bc382474ba82c90ddb38573b9eb158f1fde869f5816612ec5af"
    sha256 cellar: :any_skip_relocation, all: "795a8e706b718384c33d98f12801fbf489c654ec3b7ac3d54fe8a953bf31d0a8"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal "#{version}\n", shell_output("#{bin}/czg --version")
    # test: git staging verifies is working
    system "git", "init"
    assert_match ">>> No files added to staging! Did you forget to run `git add` ?",
      shell_output("NO_COLOR=1 #{bin}/czg 2>&1", 1)
  end
end
