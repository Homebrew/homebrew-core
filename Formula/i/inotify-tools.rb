class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.310.tar.gz"
  sha256 "725e5e1b3ff74de749c565ac82ca5885da1cce0a57c74ed155d5eba291c5cc15"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "2ac11761ff288c9f223093d89109b78eb6a23105443131621cec91b21371beec"
    sha256 cellar: :any, arm64_linux:  "f5304992f46e9eaeab57deacf09e80afe24f63fd12f7cbb0c70ea2884c383f66"
    sha256 cellar: :any, x86_64_linux: "374b2d2acffa91e17999bfa96aa27ecabc4bdeb92076b885cf36e8cd2e279e75"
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
