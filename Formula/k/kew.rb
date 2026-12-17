class Kew < Formula
  desc "Command-line music player"
  homepage "https://github.com/ravachol/kew"
  url "https://github.com/ravachol/kew/archive/refs/tags/v4.4.5.tar.gz"
  sha256 "c7f4e0a7b0936ba950b6859e7825cd8cd6b204f1a1650ace4d4aeba93ce842c0"
  license "GPL-2.0-or-later"
  head "https://github.com/ravachol/kew.git", branch: "main"

  bottle do
    manifest_sha256 "a5e30bf543e1508e9fd8c93a2471e7400595dada3841bd139c6af59938c48785"
    sha256 arm64_golden_gate: "7ee395e73e65f682ceb3d288163302e0166f8e5a42f54a6911a8ff29d4911c4e"
    sha256 arm64_tahoe:       "c18697a03cb1fdc1d3b7b943242c475496a5f278560e62bdf11c86d6de5a0f6b"
    sha256 arm64_sequoia:     "c0da99082ae2ec63b9b1c29f4297e3c0b5c8d31d9323d104fae55a4b39ca1b66"
    sha256 arm64_linux:       "4ab2d72c4b8bb6ba3d89dc87d16c498e8ecac622c9ac6f1c03c2da22d83ad45e"
    sha256 x86_64_linux:      "67f1bee75b8b9e8e568d6d3b97a0cec971f8b73db02676afb11491be38add2eb"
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
