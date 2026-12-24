class Mgba < Formula
  desc "Game Boy Advance emulator"
  homepage "https://mgba.io/"
  url "https://github.com/mgba-emu/mgba/archive/refs/tags/0.11.0.tar.gz"
  sha256 "0aa766c19087ae34ad23d85889e540c80a459f9de49ea1b76efee160bbb7aadf"
  license "MPL-2.0"
  head "https://github.com/mgba-emu/mgba.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "04d41200e175aa4fa8b1a42e799db0dd0531010c80b252d9c3c360b90830a7cf"
    sha256 arm64_golden_gate: "41d672be2ee03a082154c9851afd73117826243bbcfe5373bb8ea1099163585b"
    sha256 arm64_tahoe:       "8411364c77931ae04e12dd3b53f2774340b1b57bf38a13feb4f3698d629acf31"
    sha256 arm64_sequoia:     "4159fa434f32672ec81962e42b2d19793b4a7f0cb785e9813efd365edec522a9"
    sha256 arm64_sonoma:      "d18b171103b78bc18a6f6e20e70bd5fdfc57b222b75d9f7134fa029dd211b712"
    sha256 sonoma:            "b6f194de7413b6116a40547f1f1b704c459f92077a825a4c448748bd6d249bdb"
    sha256 arm64_linux:       "5fa6abdc364db3f23966f56256075cd45285a43af359c70b8734ca37e53978b4"
    sha256 x86_64_linux:      "222d1ca423303f2566862188a3ad8cfbf5494b812e6191b0c7ccccc7b8555e84"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "qttools" => :build

  depends_on "ffmpeg"
  depends_on "freetype"
  depends_on "json-c"
  depends_on "libepoxy"
  depends_on "libpng"
  depends_on "libzip"
  depends_on "lua"
  depends_on "qtbase"
  depends_on "qtmultimedia"
  depends_on "sdl3"

  uses_from_macos "libedit"
  uses_from_macos "sqlite"

  on_macos do
    # https://github.com/mgba-emu/mgba/issues/3129
    depends_on "libelf" => :build
  end

  on_linux do
    depends_on "elfutils"
    depends_on "libglvnd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Disable CMake fixup_bundle to prevent copying dylibs into app bundle
    inreplace "src/platform/qt/CMakeLists.txt", "fixup_bundle(", "# \\0"

    args = ["-DDISTBUILD=ON"]
    args << "-DSKIP_GIT=ON" if build.stable?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Replace SDL frontend binary with a script for running Qt frontend
    # -DBUILD_SDL=OFF would be easier, but disable joystick support in Qt frontend
    if OS.mac?
      rm bin/"mgba"
      bin.write_exec_script prefix/"mGBA.app/Contents/MacOS/mGBA"
    end
  end

  test do
    # mGBA opens a GUI with other commands, so we can only check the version
    mgba = OS.mac? ? "mGBA" : "mgba-qt"
    assert_match version.to_s, shell_output("#{bin}/#{mgba} --version")
  end
end
