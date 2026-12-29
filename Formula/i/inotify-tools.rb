class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.330.tar.gz"
  sha256 "5c264b3969994bacd706c6d38b746d2d9a6e44783014277321e3694eacae777c"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "f410896102c5680c948171a4576b06a7d29bb7429cfbe64570267bcd598390f4"
    sha256 cellar: :any, arm64_linux:  "ab54b1c4362c9dbf762f18dbf0d9a11f4b1ffabc592f75a60f4fed790c40fb49"
    sha256 cellar: :any, x86_64_linux: "3392355438847f1341cdc1313e153c6dd1269c1962da780315306cef95d7bc15"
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
