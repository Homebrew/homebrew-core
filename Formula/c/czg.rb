class Czg < Formula
  desc "Interactive Commitizen CLI that generate standardized commit messages"
  homepage "https://cz-git.qbb.sh"
  url "https://registry.npmjs.org/czg/-/czg-1.14.2.tgz"
  sha256 "984b93afdb70de23d5eb70a8472992cfb8e690729664ad1f1b3e3d263fa185ed"
  license "MIT"

  bottle do
    manifest_sha256 "b8c6293471d617d3bd4bf8ba834505bbebb462ac7a338ba2c9193a33ae347a07"
    sha256 cellar: :any_skip_relocation, all: "fad763bfde4a54238b723d68f1e8175c1d8d802296d8a97791d191972e172d13"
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
