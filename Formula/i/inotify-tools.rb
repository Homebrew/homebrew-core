class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.298.tar.gz"
  sha256 "b9f2b95e08b424b89f95c4cd8f154750d4f23c7435904cc0652864211225154d"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "d3ca55fbfdf312c18e379b9cf0feeb3fb9a6c9a9b66bf11be5ff5f1859d67611"
    sha256 cellar: :any, arm64_linux:  "96311c36593174fa72ed43c11af5e551acb0d1d9591525401bbbcfc5d8a35bb6"
    sha256 cellar: :any, x86_64_linux: "672812b5e6fe91d29d005be6b6995e3bd85bbb10b5f6f13a168b42ab83a95513"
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
