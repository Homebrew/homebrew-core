class Kew < Formula
  desc "Command-line music player"
  homepage "https://github.com/ravachol/kew"
  url "https://github.com/ravachol/kew/archive/refs/tags/v4.4.6.tar.gz"
  sha256 "5414e7798b92813e50797d3f5fa952cb342a76aaf368178a7c57b45f453d279e"
  license "GPL-2.0-or-later"
  head "https://github.com/ravachol/kew.git", branch: "main"

  bottle do
    manifest_sha256 "7a874cd88eff484b922b9161b2df9cdab430526bf767ba27163f76e7c59b527c"
    sha256 arm64_golden_gate: "f59d1316c0d0be85d7c6a6026130714ebbd9ba9f07b1cb773d05f18497ba8731"
    sha256 arm64_tahoe:       "2b0968a685c463c4d81435a2d462a479820e3a9b6b47df635443603850fa43b7"
    sha256 arm64_sequoia:     "5c8bd78ac65f5af2232746516d76cbbd462d161c67d29a80b482f167e43eb28a"
    sha256 arm64_linux:       "ed7e44fa21d37ebd007ecaec9a14fe06b51fc7ae0c802ebcc6a3429142c1a763"
    sha256 x86_64_linux:      "5f147ed93231002f43530e3e689286b44fe85e80392fb88113ed6196cea40f19"
  end

  depends_on "pkgconf" => :build
  depends_on "chafa"
  depends_on "faad2"
  depends_on "fftw"
  depends_on "glib"
  depends_on "libogg"
  depends_on "libvorbis"
  depends_on "opus"
  depends_on "opusfile"
  depends_on "taglib"

  uses_from_macos "curl"

  on_macos do
    depends_on "gdk-pixbuf"
    depends_on "gettext"
  end

  on_linux do
    depends_on "libnotify"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "LANGDIRPREFIX=#{prefix}"
    man1.install "docs/kew.1"
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath/".config"
    ENV["XDG_STATE_HOME"] = testpath/".local/state"

    (testpath/".config/kew").mkpath
    (testpath/".local/state").mkpath
    (testpath/".config/kew/kewrc").write ""

    system bin/"kew", "path", testpath

    # `kew` puts the terminal in raw mode, so it needs to own a PTY to avoid `SIGTTOU`
    output = ""
    PTY.spawn(bin/"kew", "song") do |r, _w, _pid|
      r.winsize = [40, 120]
      begin
        r.each_line { |line| output += line }
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end
    assert_match "No Music found.", output
    assert_match "Please make sure the path is set correctly", output

    assert_match version.to_s, shell_output("#{bin}/kew --version")
  end
end
