class Sdl2Compat < Formula
  desc "SDL2 compatibility layer that uses SDL3 behind the scenes"
  homepage "https://github.com/libsdl-org/sdl2-compat"
  url "https://github.com/libsdl-org/sdl2-compat/releases/download/release-2.32.76/sdl2-compat-2.32.76.tar.gz"
  sha256 "36494b2094f0db24abdc8881c00ac584dc2e2b610d32cb2ffcd6aeac61eea936"
  license "Zlib"
  compatibility_version 1
  head "https://github.com/libsdl-org/sdl2-compat.git", branch: "main"

  bottle do
    manifest_sha256 "0546251740a26101a5e43314f3a9ef9e7c6fbbf7d9d7da125a28c7306f8199cb"
    sha256 cellar: :any, arm64_golden_gate: "c65812fbc867c82a42dabb76fd8cf554b765790ed7b866a93e8cb419b4eb7b28"
    sha256 cellar: :any, arm64_tahoe:       "a21dc9f50e007ec2a632bf307cf311ef36b8a31f84d3f883827c9f0deb706af3"
    sha256 cellar: :any, arm64_sequoia:     "ee8bc75ce84d5185e1ae78202048738106c03d93536b367d72c9d2c82cac86f8"
    sha256 cellar: :any, arm64_linux:       "93d50b8ecc936af1053fb3de217a354f26385bbd1e530f34a399439bf3ec9419"
    sha256 cellar: :any, x86_64_linux:      "252e6fa2eb31dd46f5b4373d9cbe4da10adc57cf0647553b68e0d33760ec7bb4"
  end

  depends_on "cmake" => :build
  depends_on "sdl3" => :no_linkage

  deny_network_access!

  def install
    args = ["-DCMAKE_INSTALL_RPATH=#{rpath(target: formula_opt_lib("sdl3"))}"] if OS.mac?

    # We override install_prefix to make sure substituted CMAKE_INSTALL_FULL_* use
    # HOMEBREW_PREFIX path because most build scripts assume that all SDL modules
    # are installed to the same prefix. Consequently SDL stuff cannot be keg-only
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args(install_prefix: HOMEBREW_PREFIX)
    system "cmake", "--build", "build"
    system "cmake", "--install", "build", "--prefix", prefix
    (lib/"pkgconfig").install_symlink "sdl2-compat.pc" => "sdl2.pc"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <SDL.h>

      int main(void) {
        if (SDL_Init(SDL_INIT_VIDEO) < 0) {
          SDL_Log("SDL_Init failed: %s", SDL_GetError());
          return 1;
        }
        SDL_Quit();
        return 0;
      }
    C

    flags = shell_output("#{bin}/sdl2-config --cflags --libs").chomp
    refute_match prefix.realpath.to_s, flags
    refute_match opt_prefix.to_s, flags

    system ENV.cc, "test.c", "-o", "test", *flags.split
    ENV["SDL_VIDEODRIVER"] = "dummy"
    system "./test"
  end
end
