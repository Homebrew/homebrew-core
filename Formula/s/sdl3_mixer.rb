class Sdl3Mixer < Formula
  desc "Sample multi-channel audio mixer library"
  homepage "https://github.com/libsdl-org/SDL_mixer"
  url "https://github.com/libsdl-org/SDL_mixer/releases/download/release-3.2.6/SDL3_mixer-3.2.6.tar.gz"
  sha256 "21ae2d101350e0aae075383c01a51aa5a66f18bf87181fd83df1707926b50569"
  license "Zlib"
  compatibility_version 1
  head "https://github.com/libsdl-org/SDL_mixer.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(?:release[._-])?v?(3(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3cb3e75f678d3ffffd4431548b46bbd8ee8c91c53b75a779a5f17929e9ed72c5"
    sha256 cellar: :any, arm64_golden_gate: "8b9cc5d120c6d2f915056459d6997917fc38b11f7072e0cff40666763fadf9a6"
    sha256 cellar: :any, arm64_tahoe:       "55dad5acc344852a5c617c59f23bccb26b193edae7eeb7163765582038618471"
    sha256 cellar: :any, arm64_sequoia:     "29ac161f6319ad1c78e4861e75529212e1ea3cf504d2263e28c1d0fc1a52ddfd"
    sha256 cellar: :any, arm64_linux:       "5bc2f8aa1cfaacf1f7b287731c69f3164062e1af0843cbbc77b47e2bb4d4dd0d"
    sha256 cellar: :any, x86_64_linux:      "3d0d0afd9c7e49b4bdfbb450a0f30db1db60706dbfa64152f0a3541e8f73ea3c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "flac"
  depends_on "fluid-synth"
  depends_on "game-music-emu"
  depends_on "libvorbis"
  depends_on "libxmp"
  depends_on "mpg123"
  depends_on "opusfile"
  depends_on "sdl3"
  depends_on "wavpack"

  deny_network_access!

  def install
    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DSDLMIXER_STRICT=ON
      -DSDLMIXER_DEPS_SHARED=OFF
      -DSDLMIXER_VENDORED=OFF
      -DSDLMIXER_EXAMPLES=OFF
      -DSDLMIXER_TESTS=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <SDL3_mixer/SDL_mixer.h>
      #include <stdlib.h>

      int main()
      {
          int result = MIX_Init();
          MIX_Quit();
          return result != 0 ? EXIT_SUCCESS : EXIT_FAILURE;
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-I#{include}", "-L#{lib}", "-lSDL3_mixer"
    system "./test"
  end
end
