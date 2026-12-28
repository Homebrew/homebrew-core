class EasyrpgPlayer < Formula
  desc "RPG Maker 2000/2003 games interpreter"
  homepage "https://easyrpg.org/"
  url "https://easyrpg.org/downloads/player/0.8.2/easyrpg-player-0.8.2.tar.xz"
  sha256 "9e5177fe74aee1a128a1c3d7e647611d504967ede1300968ec69d6396fbbfe36"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://easyrpg.org/player/downloads/"
    regex(/href=.*?easyrpg-player[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "317aee18b0f262379b53279d166cad1da5d1d873fd012695bc5f6da699e27874"
    sha256 cellar: :any, arm64_golden_gate: "728e0d8e0d68a435ab2b154071cb251c3b26d6bf30fb95e3dae1718544bd8f3a"
    sha256 cellar: :any, arm64_tahoe:       "6adf97aaf1d96ac4123e308eca199665827c6bd6bf922676bd7833f9bf1a4280"
    sha256 cellar: :any, arm64_sequoia:     "5208ffcedf2273b997f8601d242f9e311534fec03833356c2bb5b05ddcee7e8b"
    sha256 cellar: :any, arm64_linux:       "4757a70d346682cd4f81e635d2ec0ef8df2d7021c9f4d25223eaa97ea8a10d82"
    sha256 cellar: :any, x86_64_linux:      "1a2686bfb13294f38ddce3d9ec916ce4421d1247f39caca5e2359558704635b3"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "fmt"
  depends_on "freetype"
  depends_on "harfbuzz"
  depends_on "icu4c@79"
  depends_on "liblcf"
  depends_on "libpng"
  depends_on "libsndfile"
  depends_on "libvorbis"
  depends_on "libxmp"
  depends_on "mpg123"
  depends_on "pixman"
  depends_on "sdl3"
  depends_on "speexdsp"

  uses_from_macos "expat"

  on_macos do
    depends_on "inih"
    depends_on "libogg"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    if OS.mac?
      prefix.install "build/EasyRPG Player.app"
      bin.write_exec_script prefix/"EasyRPG Player.app/Contents/MacOS/EasyRPG Player"
      mv bin/"EasyRPG Player", bin/"easyrpg-player"
    end
  end

  test do
    assert_match "EasyRPG Player #{version}", shell_output("#{bin}/easyrpg-player -v")
  end
end
