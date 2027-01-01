class Enigma < Formula
  desc "Puzzle game inspired by Oxyd and Rock'n'Roll"
  homepage "https://www.nongnu.org/enigma/"
  license "GPL-2.0-or-later"
  revision 2

  stable do
    url "https://github.com/Enigma-Game/Enigma/releases/download/1.30/Enigma-1.30-src.tar.gz"
    sha256 "ae64b91fbc2b10970071d0d78ed5b4ede9ee3868de2e6e9569546fc58437f8af"

    # Fix saving of corrupted score files, which stop Enigma from starting again.
    # Whether this happens depends on the compiler. Remove with the next release.
    # https://github.com/Enigma-Game/Enigma/issues/87
    patch do
      url "https://github.com/Enigma-Game/Enigma/commit/70662889358bd1cc0a4bd47de0cc507e8123e63b.patch?full_index=1"
      sha256 "91c1868a3df7b180fe2883c416b85c0e5c7dd7fb52efdd8bcab81dd05acace23"
      type :backport
      resolves "https://github.com/Enigma-Game/Enigma/issues/87"
    end

    # Add an include that the patch above needs to build with GCC
    patch do
      url "https://github.com/Enigma-Game/Enigma/commit/ab9967a7c7440ce5d3908c8b6eb63cb5a22cfef1.patch?full_index=1"
      sha256 "301a76d419388918bc2560bb6887c8cc5e9700f5d169f42b8bf6eb1bd0a25566"
      type :backport
    end
  end

  livecheck do
    url :stable
    regex(/v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "7bd476cfa5a9a281bf8d56ea8c75504538a94bb0dbe93e08a267d5236d0bffaf"
    sha256 arm64_golden_gate: "8ea187968e76b484237bb8e9295ddedc66eb6a640cbe0858bc7d397d0deb630e"
    sha256 arm64_tahoe:       "10b0cd3364cfc8994f9a702a205e87968c36000fd23bf18c10bf0c8974e905dd"
    sha256 arm64_sequoia:     "fc97d79fdc16bd8a249d43dca89623fe82aaa04b37deea691bc9b64d6ecffe71"
    sha256 arm64_sonoma:      "e828d5f71b45bd8d245e19585a681f4f8fc580a5774b577ee02255192b4eddbd"
    sha256 sonoma:            "37bc631fd1d8ec80a8a17a6634f9cfe0f089eb94cdf4128940bfe1f79e2cb830"
    sha256 arm64_linux:       "5b08fcc7d57a457dd3fb211db55f2e187daadafe6699891f818b644281adb44f"
    sha256 x86_64_linux:      "ca6b0609a467268d92dfe296d79b9dc31fd1dc126d4a9e3ed7d2af6c79f8fbc8"
  end

  head do
    url "https://github.com/Enigma-Game/Enigma.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "texi2html" => :build
  end

  depends_on "imagemagick" => :build
  depends_on "pkgconf" => :build

  depends_on "enet"
  depends_on "freetype"
  depends_on "libpng"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"
  depends_on "sdl2_mixer"
  depends_on "sdl2_ttf"
  depends_on "xerces-c"

  uses_from_macos "curl"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--with-system-enet", *std_configure_args
    system "make", "install"
  end

  test do
    assert_equal "Enigma v#{version}", shell_output("#{bin}/enigma --version").chomp
  end
end
