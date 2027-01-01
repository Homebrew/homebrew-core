class SevenKingdomsAmbition < Formula
  desc "Real-time strategy game, based on 7K:AA by Trevor Chan of Enlight Software"
  homepage "https://sourceforge.net/projects/seven-kingdoms-ambition/"
  url "https://downloads.sourceforge.net/seven-kingdoms-ambition/v3.2.16/seven-kingdoms-ambition-code-v3.2.16.zip"
  sha256 "b3988f28591b4b186597b66bafb6bd38f35fa18a8d3b10b0e447bcb1a342fe83"
  license "GPL-2.0-or-later"
  revision 1

  livecheck do
    url :stable
    regex(%r{url=.*/v?(\d+(?:\.\d+)+)/seven-kingdoms-ambition-code-v?\1\.z}i)
  end

  bottle do
    manifest_sha256 "1f1903b44e0be3e5f2fcb168ed83edf263663307cf35b4650a14bfd961f66872"
    sha256 arm64_golden_gate: "15f024a764c9e428805e764217ecdb9b45f9b8a329e15c47a2892ed396657d6c"
    sha256 arm64_tahoe:       "24c8dcc29ae53ebfcf31de954b3092d075f0eb1fc9e18a58fa6c3128b7e05679"
    sha256 arm64_sequoia:     "93d9201ee294bd74dbd958f11697a8eb3f2d6049a97f441a120f2e5d0b03d8d1"
    sha256 arm64_linux:       "5ebd67e0137d0c13bc84f66190a171a5fe42252cd89b1fdafbe276895ca3d30e"
    sha256 x86_64_linux:      "bf989d046b694764e1fe8e1787d0109c2931114fb9e878dbc9fec5a187d2d9bf"
  end

  depends_on "autoconf" => :build
  depends_on "autoconf-archive" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build

  depends_on "boost"
  depends_on "sdl2-compat"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "openal-soft"

    # Multiplayer needs `-mfpmath=387`, which only GCC supports on x86
    on_intel do
      depends_on "curl"
      depends_on "enet"

      fails_with :gcc do
        version "13"
        cause "Requires C++20 `std::chrono::parse`"
      end
    end
  end

  deny_network_access!

  def install
    system "autoreconf", "--verbose", "--install"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    pid = spawn bin/"7k-ambition", "-win", "-demo"
    sleep 10
    system "kill", "-9", pid
  end
end
