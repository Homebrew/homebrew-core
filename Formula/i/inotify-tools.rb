class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.322.tar.gz"
  sha256 "456e868c5de124bd18e24d4c9231fc3e73109038bf245230e503ec8bbd1b47fe"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "772fb830dc9636799c1f167e6680f4af965d9b681d9d384ec06a29cca1e0339e"
    sha256 cellar: :any, arm64_linux:  "5abb7aa106352349063729b9e66145adf0bf08d2525cb764c9fe7b04ca686bb1"
    sha256 cellar: :any, x86_64_linux: "56acc35e64694941d4232889ebf19c0af8af8cc6845c5533fe10961501e2a1a9"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Stamp the full version like `make dist` does, as the tarball has no git history
    (buildpath/"VERSION").atomic_write "#{version}\n"
    system "make", "install", "prefix=#{prefix}", "mandir=#{man}", "CARGOFLAGS=--locked --offline"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/inotifywait --help", 1)

    touch "test.txt"
    stdin, stdout, stderr, = Open3.popen3("#{bin}/inotifywatch test.txt --timeout 2")
    stdin.close
    assert_match "Establishing watches", stderr.read
    stdout.close
    stderr.close
  end
end
