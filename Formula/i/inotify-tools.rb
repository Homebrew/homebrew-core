class InotifyTools < Formula
  desc "C library and command-line programs providing a simple interface to inotify"
  homepage "https://github.com/inotify-tools/inotify-tools"
  url "https://github.com/inotify-tools/inotify-tools/archive/refs/tags/4.26.346.tar.gz"
  sha256 "c31c2e91232ff60830a0032b086d63b80759601cd795cfa4166f14b0b5aeb04b"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "e8eef45eb8aa0e4b4e77f1e2f513fdc1816269b61a6cb9c80d70ac6151cda439"
    sha256 cellar: :any, arm64_linux:  "593a933e11e03eec04d6a3db9f92edb073728297a4d50319c0ca5df391bd70be"
    sha256 cellar: :any, x86_64_linux: "3d57975a02f8cd5685aa77cd0e8ab9d3f65275350b189e32663264f1cf423717"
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
