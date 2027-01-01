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
    manifest_sha256 "111d69bb323e97552eccb60cb99b2fa413ede6a60d5b3d898b8e70193e57ba44"
    sha256 arm64_golden_gate: "d2ce5a115d7bde80fee288ded07483f1582db468fae521646b766ba4b6a34784"
    sha256 arm64_tahoe:       "0b8c9ea0a07ca7d8878b8b5832f5c13a315a1f183f5aee1f5c90cbfffc8a5d67"
    sha256 arm64_sequoia:     "39f10567789855bc3daf59e94935b3a147bb63433c05e8127201495d646b1b51"
    sha256 arm64_linux:       "863b4d1f009e7c805623f1b1fc66f079460d735f409583358ccc528efd6b44cc"
    sha256 x86_64_linux:      "f472427aa6d78435ded53814665447b95a658a2b06b9485a627b09780994de2e"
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
