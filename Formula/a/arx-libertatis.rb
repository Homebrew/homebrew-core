class ArxLibertatis < Formula
  desc "Cross-platform, open source port of Arx Fatalis"
  homepage "https://arx-libertatis.org/"
  url "https://arx-libertatis.org/files/arx-libertatis-1.2.1/arx-libertatis-1.2.1.tar.xz"
  sha256 "aafd8831ee2d187d7647ad671a03aabd2df3b7248b0bac0b3ac36ffeb441aedf"
  license "GPL-3.0-or-later"
  revision 1

  livecheck do
    url "https://arx-libertatis.org/files/"
    regex(%r{href=["']?arx-libertatis[._-]v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  bottle do
    rebuild 3
    manifest_sha256 "87337613c153da5522728c29b527583c918dcf354cd19a3f421ebc36c9d2667c"
    sha256 arm64_golden_gate: "c8b7ed8c9344bc5404b2274d536f699f8ad3661c5f86cc17a8d712df206fca15"
    sha256 arm64_tahoe:       "22643113ca45d33786467ecb22474e5f0c5c385ab75bde1aa3bce79bdf5409a8"
    sha256 arm64_sequoia:     "e4cec5df251e7778a903566c290c3bd5d48412371feca59b1d8f5a26654f9384"
    sha256 arm64_linux:       "23130a9bb4097f505cf0ad26d07351ad34f897951eaa6aa78dae29fc8896f6a1"
    sha256 x86_64_linux:      "60c9653f757548e455a972e0e048808bdbcebedac98f1819de135443f5c58434"
  end

  head do
    url "https://github.com/arx/ArxLibertatis.git", branch: "master"

    resource "arx-libertatis-data" do
      url "https://github.com/arx/ArxLibertatisData.git", branch: "master"
    end
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "glm" => :build
  depends_on "freetype"
  depends_on "innoextract"
  depends_on "libepoxy"
  depends_on "sdl2-compat"

  on_linux do
    depends_on "libglvnd"
    depends_on "openal-soft"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "rnv", because: "both install `arx` binaries"

  deny_network_access!

  def install
    args = %w[
      -DBUILD_CRASHREPORTER=OFF
      -DSTRICT_USE=ON
      -DWITH_OPENGL=epoxy
      -DWITH_SDL=2
    ]
    # Install PNG icons: generating the `.icns` needs `iconutil`, which the build sandbox's mach-lookup policy breaks
    args << "-DICON_TYPE=png"

    # Install prebuilt icons to avoid inkscape and imagemagick deps
    if build.head?
      (buildpath/"arx-libertatis-data").install resource("arx-libertatis-data")
      args << "-DDATA_FILES=#{buildpath}/arx-libertatis-data"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      This package only contains the Arx Libertatis binary, not the game data.
      To play Arx Fatalis you will need to obtain the game from GOG.com and
      install the game data with:

        arx-install-data /path/to/setup_arx_fatalis.exe
    EOS
  end

  test do
    output = shell_output("#{bin}/arx --list-dirs")
    assert_match "User directories (select first existing)", output
  end
end
