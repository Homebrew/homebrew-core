class GitStandup < Formula
  desc "Git extension to generate reports for standup meetings"
  homepage "https://github.com/nilbuild/git-standup"
  url "https://github.com/nilbuild/git-standup/archive/refs/tags/2.3.2.tar.gz"
  sha256 "48d5aaa3c585037c950fa99dd5be8a7e9af959aacacde9fe94143e4e0bfcd6ba"
  license "MIT"
  head "https://github.com/nilbuild/git-standup.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "f7e0502bb82c3bbb6e2a9062a935578c73493a53695b61da5b1adde6d9edac39"
    sha256 cellar: :any_skip_relocation, all: "592920ec8fc670fd61e01e6526d4e016e9cbfd7585fed0803c418e62705696d8"
  end

  conflicts_with "git-extras", because: "both install `git-standup` binaries"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    system "git", "init"
    (testpath/"test").write "test"
    system "git", "add", testpath/"test"
    system "git", "commit", "--message", "test"
    system "git", "standup"
  end
end
