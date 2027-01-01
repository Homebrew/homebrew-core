class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.354.tar.gz"
  sha256 "70a13bd49bc6b726933f08fbb9b241722be1d5d661afcbd1b0298c51029219a4"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "baeb8dd045934633e4257a060e53ed3c7c3000522dcd59cfea0496f7699d831c"
    sha256 cellar: :any, arm64_linux:  "2672d23d3431d6dfc81849679cd3badac505bc341968103b1d83d1abab3c48bc"
    sha256 cellar: :any, x86_64_linux: "59d4c68161991d08bd693ec42c3d307ba0feffd62312ee8436f1d1b7d10d58f0"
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
