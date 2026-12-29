class Supertux < Formula
  desc "Classic 2D jump'n run sidescroller game"
  homepage "https://www.supertux.org/"
  license "GPL-3.0-or-later"

  stable do
    url "https://github.com/SuperTux/supertux/releases/download/v0.7.0.1/SuperTux-v0.7.0.1-Source.tar.gz"
    sha256 "c3a3813bc57b8267960e4fcc33afe5f5cb468abe2a288fe58da4f288d0d7442c"

    depends_on "sdl2-compat"
    depends_on "sdl2_image"
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "a388ac949826d3611e1fbf152f334468495e6d81d3941b7f589ce84e7d3e6ba8"
    sha256 cellar: :any, arm64_golden_gate: "2536770b327df22b14a57e504448da8d54eed2194852ee8b4e1470adad891ffb"
    sha256 cellar: :any, arm64_tahoe:       "8aa9858fbd6fa5387e1e1ea6b14ffd1f32b6c00f78441e7a3c6a3d23abe8a82e"
    sha256 cellar: :any, arm64_sequoia:     "56b6831d908f9948519edc9ca52c6505500528b41215f358d8f5b9ae95b78a81"
    sha256 cellar: :any, arm64_linux:       "668491e67979d9c12d6221465212eb64efb71672f5b62b7c18873a3e059155f8"
    sha256 cellar: :any, x86_64_linux:      "31094f0f277168bcdbdbc25c243603eb682d6249becb4e1be3b0dc0856900911"
  end

  head do
    url "https://github.com/SuperTux/supertux.git", branch: "master"

    depends_on "sdl3"
    depends_on "sdl3_image"
    depends_on "sdl3_ttf"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "fmt"
  depends_on "freetype"
  depends_on "glew"
  depends_on "glm"
  depends_on "libogg"
  depends_on "libpng"
  depends_on "libvorbis"
  depends_on "openal-soft"
  depends_on "physfs"

  uses_from_macos "curl"

  on_linux do
    depends_on "libglvnd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = [
      "-DINSTALL_SUBDIR_BIN=bin",
      "-DINSTALL_SUBDIR_SHARE=share/supertux",
      # Without the following option, Cmake intend to use the library of MONO framework.
      "-DPNG_PNG_INCLUDE_DIR=#{formula_opt_include("libpng")}",
      "-DCMAKE_INSTALL_RPATH=#{rpath}",
      # Avoid bundling dependency dylibs into `MacOS/` and overriding the rpath
      "-DDISABLE_CPACK_BUNDLING=ON",
      "-DINSTALL_SUBDIR_DOC=share/doc/supertux2",
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Remove unnecessary app bundle skeleton
    rm_r(prefix/"SuperTux.app") if OS.mac?
  end

  test do
    (testpath/"config").write "(supertux-config)"
    assert_equal "supertux2 v#{version}", shell_output("#{bin}/supertux2 --userdir #{testpath} --version").chomp
  end
end
