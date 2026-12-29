class Czg < Formula
  desc "Interactive Commitizen CLI that generate standardized commit messages"
  homepage "https://cz-git.qbb.sh"
  url "https://registry.npmjs.org/czg/-/czg-1.14.2.tgz"
  sha256 "984b93afdb70de23d5eb70a8472992cfb8e690729664ad1f1b3e3d263fa185ed"
  license "MIT"

  bottle do
    manifest_sha256 "2d498a387a1304d19df5ffdfe0dc2871eef01b6821550e6bc746b05a2c3d5c7d"
    sha256 cellar: :any_skip_relocation, all: "8bcefc796ea2697f029cbbf4292d08021862b3d65f3b9bf6cc692b835ef436ed"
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
