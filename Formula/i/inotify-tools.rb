class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.302.tar.gz"
  sha256 "c926a7d3cf766809420ca249cc915ec30748d6b26b8b0519c01265b17d22bda7"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "9260b28705b17d5a29db161a70ccc1e3f57bf9e9251872df21ba051baaae804c"
    sha256 cellar: :any, arm64_linux:  "446e6fd5e40e1200677ecab3131189d9a8c2885c906942ce7b2f6613787532a3"
    sha256 cellar: :any, x86_64_linux: "fab83a0a3eb5af53dd8fa5f45ac9785ccae5030e41d87df72b67b16793cde1d2"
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
