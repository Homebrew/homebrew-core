class Solarus < Formula
  desc "Action-RPG game engine"
  homepage "https://www.solarus-games.org/"
  url "https://gitlab.com/solarus-games/solarus.git",
      tag:      "v2.1.4",
      revision: "29437e8a98263b1c9c2b742c39894a8eb6a2c200"
  license "GPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "1c817bfafd0f529f629165a6032b4c8f591bca60931d38924e5fa12291076de6"
    sha256               arm64_golden_gate: "c06930813bffb2f5bc7b0c1042ac73b4a6fea2258345e659fa06494040812a83"
    sha256               arm64_tahoe:       "bc24b44e0d524bb44681802ba84aee1998a72d8b61a3a7093329fd7e4234ca34"
    sha256               arm64_sequoia:     "9bee1edfb8a5fe088764b87f3b2ee9760d4b176109935b3dff11edbd65b9049d"
    sha256               arm64_linux:       "ee5cbed56f02ffc39ebabb92d2bd813779116b7e81e45d225c6bac7a382b52b2"
    sha256 cellar: :any, x86_64_linux:      "62240598cf5e7fbe8659ef4fdfcc3cf354f4c62524871384192c0016105f97f0"
  end

  depends_on "cmake" => :build
  depends_on "glm"
  depends_on "libmodplug"
  depends_on "libogg"
  depends_on "libvorbis"
  depends_on "luajit"
  # Upstream only supports OpenAL Soft and not macOS OpenAL.framework
  # https://gitlab.com/solarus-games/solarus/-/blob/dev/cmake/modules/FindOpenAL.cmake?ref_type=heads#L38
  depends_on "openal-soft"
  depends_on "physfs"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"
  depends_on "sdl2_ttf"

  on_linux do
    depends_on "libglvnd" => :no_linkage # dlopen by glad
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DSOLARUS_ARCH=#{Hardware::CPU.arch}",
                    "-DSOLARUS_GUI=OFF",
                    "-DSOLARUS_TESTS=OFF",
                    "-DVORBISFILE_INCLUDE_DIR=#{formula_opt_include("libvorbis")}",
                    "-DOGG_INCLUDE_DIR=#{formula_opt_include("libogg")}",
                    "-DGLM_INCLUDE_DIR=#{formula_opt_include("glm")}",
                    "-DPHYSFS_INCLUDE_DIR=#{formula_opt_include("physfs")}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"solarus-run", "-help"
  end
end
