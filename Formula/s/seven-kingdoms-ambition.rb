class SevenKingdomsAmbition < Formula
  desc "Real-time strategy game, based on 7K:AA by Trevor Chan of Enlight Software"
  homepage "https://sourceforge.net/projects/seven-kingdoms-ambition/"
  url "https://downloads.sourceforge.net/seven-kingdoms-ambition/v3.2.16/seven-kingdoms-ambition-code-v3.2.16.zip"
  sha256 "b3988f28591b4b186597b66bafb6bd38f35fa18a8d3b10b0e447bcb1a342fe83"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*/v?(\d+(?:\.\d+)+)/seven-kingdoms-ambition-code-v?\1\.z}i)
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
