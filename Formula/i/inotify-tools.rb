class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.318.tar.gz"
  sha256 "9e0e05e3eb902dd85554f92d6b83d6ff8b75f51eff8cbbf85823254f5ce07e90"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "83bb76674b274d4b262c6bff7c601eb81c1a628c1b8e53ea4a4b23ee14a98711"
    sha256 cellar: :any, arm64_linux:  "ae8fbaa71f53460a9158c90742c715601283139e477167db4f0c0fe16f1fcf64"
    sha256 cellar: :any, x86_64_linux: "8ca41764ed8465b526a18eb9ad34fca2c6752b6a850f87ea11117ee130b37d21"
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
