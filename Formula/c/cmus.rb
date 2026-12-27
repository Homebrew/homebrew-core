class Cmus < Formula
  desc "Music player with an ncurses based interface"
  homepage "https://cmus.github.io/"
  url "https://github.com/cmus/cmus/archive/refs/tags/v2.13.1.tar.gz"
  sha256 "b328827cfbb683e645d236d58d633127a2ed3eb703377151b18ad8a66b1f6837"
  license "GPL-2.0-or-later"
  head "https://github.com/cmus/cmus.git", branch: "master"

  bottle do
    manifest_sha256 "dfe7fc9ae3ad41738175516f36ca7fc647f21e273840a7c63a7d05c6ee956eab"
    sha256 arm64_golden_gate: "5ae5c906c646f2f879508b904c731e6ed194abcda9e36c04028e6791fc774d7d"
    sha256 arm64_tahoe:       "abc235f2f4b297048cd83cc7ce4770a3b61282cdeefab0d225fb08ff5960282c"
    sha256 arm64_sequoia:     "b991d252c9d9e610057449153c48be7a3cb7d940f9aac4b99cd0621f6d6cc90d"
    sha256 arm64_linux:       "e6b2110932e2d9101d57ccebc4f82406009994252510aabf2aefe13221ea9221"
    sha256 x86_64_linux:      "cdd8d11d3cd92751346310e452f2014784bae4e69a449532f24a047b91d9beab"
  end

  depends_on "pkgconf" => :build
  depends_on "faad2"
  depends_on "ffmpeg"
  depends_on "flac"
  depends_on "libao" # See https://github.com/cmus/cmus/issues/1130
  depends_on "libvorbis"
  depends_on "mad"
  depends_on "ncurses"
  depends_on "opusfile"

  on_linux do
    depends_on "alsa-lib"
    depends_on "pulseaudio"
  end

  deny_network_access!

  def install
    # https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=765634#10
    # https://www.gnu.org/licenses/license-list.html#MPL
    # https://www.mozilla.org/en-US/MPL/1.1/FAQ/
    odie "mp4v2 is licensed under MPL-1.1 which is incompatible with GPL!" if deps.map(&:name).include?("mp4v2")

    args = [
      "prefix=#{prefix}",
      "mandir=#{man}",
      "CONFIG_WAVPACK=n",
      "CONFIG_MPC=n",
      "CONFIG_AO=y",
    ]
    system "./configure", *args
    system "make", "install"
  end

  test do
    plugins = shell_output("#{bin}/cmus --plugins")
    expected_plugins = %w[
      aac
      cue
      ffmpeg
      flac
      mad
      mp4
      opus
      vorbis
      wav
      ao
    ]
    expected_plugins += OS.mac? ? %w[coreaudio] : %w[alsa pulse]

    expected_plugins.each do |plugin|
      assert_match plugin, plugins, "#{plugin} plugin not found!"
    end
  end
end
