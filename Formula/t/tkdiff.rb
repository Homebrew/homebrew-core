class Tkdiff < Formula
  desc "Graphical side by side diff utility"
  homepage "https://tkdiff.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/tkdiff/tkdiff/6.0/tkdiff-6-0.zip"
  version "6.0"
  sha256 "4fa27c87846c1d6635da5beaa90ce4561638ee25a9169e455175afcf5288e453"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    regex(%r{url=.*?/tkdiff/v?(\d+(?:\.\d+)+)/[^"]+?\.zip}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "3e7287b986200aaaa5d392d036f41f00f2db0b6208ef3f8c1d6a19bb72e6c0e1"
    sha256 cellar: :any_skip_relocation, all: "0d252a16273fc3118cb657242250606329c9076ea30a20ba5ecbffd2b7d304d5"
  end

  depends_on "tcl-tk"

  on_linux do
    depends_on "xorg-server" => :test
  end

  deny_network_access!

  def install
    bin.install "tkdiff"
  end

  test do
    tkdiff = bin/"tkdiff"
    assert_path_exists tkdiff
    return if OS.mac? # unable to run tkdiff in macOS sandbox

    IO.pipe do |read_io, write_io|
      pid = spawn(formula_opt_bin("xorg-server")/"Xvfb", "-displayfd", write_io.fileno.to_s, write_io => write_io)
      write_io.close
      ENV["DISPLAY"] = ":#{read_io.read.strip}"
      assert_match "tkdiff FSPEC1 FSPEC2", shell_output("#{tkdiff} --help")
    ensure
      if pid
        Process.kill "TERM", pid
        Process.wait pid
      end
    end
  end
end
