class Sdl3Image < Formula
  desc "Library for loading images as SDL surfaces and textures"
  homepage "https://github.com/libsdl-org/SDL_image"
  url "https://github.com/libsdl-org/SDL_image/releases/download/release-3.4.10/SDL3_image-3.4.10.tar.gz"
  sha256 "081f583c499b34e0b573d84b7e13cdb6f74328eb35510e1a38504f22a20f7ebb"
  license "Zlib"
  compatibility_version 1
  head "https://github.com/libsdl-org/SDL_image.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:release[._-])?v?(3(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "704f087feaa8749b4d24ef5c13f588b623efb1ddf622781f35490b21985ad4e6"
    sha256 cellar: :any, arm64_golden_gate: "f09704590a25428c1d9397727bae9768f34b666210cfa5bcaefa73b9959193b4"
    sha256 cellar: :any, arm64_tahoe:       "c4bbe62a895a69a9f1245e727faf9d8781901e4eb1857d84d62faa29fdaf93c3"
    sha256 cellar: :any, arm64_sequoia:     "08990332c822a03d69eba0c97c65fbbc2af1fb878f67ddf4caa40d6f3c4d7a87"
    sha256 cellar: :any, arm64_linux:       "a3128b1cfa03d436e3ea59e22039a0c56b8ad6cdb15a4b1929508db3a0477ba9"
    sha256 cellar: :any, x86_64_linux:      "c9d0957e2d5873ae77bf8657c5fd166182d1b2e665378cb29f4ed45f2d8fde2d"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "jpeg-turbo"
  depends_on "jpeg-xl"
  depends_on "libavif"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "sdl3"
  depends_on "webp"

  uses_from_macos "perl" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".",
                    "-B", "build",
                    "-DSDLIMAGE_BACKEND_IMAGEIO=OFF",
                    "-DSDLIMAGE_BACKEND_STB=OFF",
                    "-DSDLIMAGE_DEPS_SHARED=OFF",
                    "-DSDLIMAGE_INSTALL_MAN=ON",
                    "-DSDLIMAGE_JXL=ON",
                    "-DSDLIMAGE_STRICT=ON",
                    "-DSDLIMAGE_SAMPLES=OFF",
                    "-DSDLIMAGE_TESTS=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <SDL3_image/SDL_image.h>
      #include <stdlib.h>

      int main() {
        return IMG_Version() == SDL_IMAGE_VERSION ? EXIT_SUCCESS : EXIT_FAILURE;
      }
    C
    system ENV.cc, "test.c", "-I#{formula_opt_include("sdl3")}", "-L#{lib}", "-lSDL3_image", "-o", "test"
    system "./test"
  end
end
