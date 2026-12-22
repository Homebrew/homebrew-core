class Gitwatch < Formula
  desc "Watch a file or folder and automatically commit changes to a git repo easily"
  homepage "https://github.com/gitwatch/gitwatch"
  url "https://github.com/gitwatch/gitwatch/archive/refs/tags/v0.7.tar.gz"
  sha256 "4f9a8e15e3fc108ff9249e3f367e4d655c22221edc609f076d6e3790e26ec997"
  license "GPL-3.0-or-later"
  head "https://github.com/gitwatch/gitwatch.git", branch: "master"

  bottle do
    manifest_sha256 "7e90042850df428d386e41eb07b70455a48b6a6707e8c9ac52a548356ea5a78a"
    sha256 cellar: :any_skip_relocation, all: "988189a644a613efbb69e2e7ab61906601c2d96a7e0d969c3378910ba7e671a9"
  end

  depends_on "coreutils"

  on_macos do
    depends_on "fswatch"
  end

  on_linux do
    depends_on "inotify-tools"
  end

  deny_network_access!

  def install
    bin.install "gitwatch.sh" => "gitwatch"
  end

  test do
    ENV["GIT_CONFIG_GLOBAL"] = "#{testpath}/.gitconfig"

    repo = testpath/"repo"
    system "git", "config", "--global", "user.email", "gitwatch-ci-test@brew.sh"
    system "git", "config", "--global", "user.name", "gitwatch"
    system "git", "init", repo
    # The sandbox denies FSEvents, so make `fswatch` poll instead
    watcher_args = OS.mac? ? ["-e", "--monitor=poll_monitor"] : []
    with_test_process(bin/"gitwatch", "-m", "Update", *watcher_args, repo, signal: "-TERM", pgroup: true) do
      sleep 15
      touch repo/"file"
      sleep 15
      assert_match "Update", shell_output("git -C #{repo} log -1")
    end
  end
end
