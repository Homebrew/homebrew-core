class GameMusicEmu < Formula
  desc "Videogame music file emulator collection"
  homepage "https://github.com/libgme/game-music-emu"
  url "https://github.com/libgme/game-music-emu/archive/refs/tags/0.6.6.tar.gz"
  sha256 "26cc300d0259b694fa228502a51e5cda9c9897d6a82389fb93ce7a261511708d"
  license one_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later"]
  compatibility_version 1
  head "https://github.com/libgme/game-music-emu.git", branch: "master"

  bottle do
    manifest_sha256 "d6cec6271517322baf7ef3b2118ce5d5d32b81faa44fb1f0545f3cf00e94538b"
    sha256 cellar: :any, arm64_golden_gate: "a0763683cdf9358817319602a361950762b4681190d85dbba4f6aa2684ce42d0"
    sha256 cellar: :any, arm64_tahoe:       "36945554c58a358b3ecbbfd68c9a37933340dd724e123776e44942de9c65eaa0"
    sha256 cellar: :any, arm64_sequoia:     "76c969c1cc16c0d3dd387c9111c840abc4b0afff5c6dcf36bbb8c551ba8162a9"
    sha256 cellar: :any, arm64_linux:       "dd340c6e6f2abf334c0ddb0e7b55e0904cee033d1a477c313c4dba993411b4a6"
    sha256 cellar: :any, x86_64_linux:      "e726df372bad376138ed3992c5b1e204358c353217ea6721d41170415fe4fb23"
  end

  depends_on "cmake" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DENABLE_UBSAN=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <gme/gme.h>
      int main(void)
      {
        Music_Emu* emu;
        gme_err_t error;

        error = gme_open_data((void*)0, 0, &emu, 44100);

        if (error == gme_wrong_file_type) {
          return 0;
        } else {
          return -1;
        }
      }
    C

    if OS.mac?
      ubsan_libdir = Dir["#{MacOS::CLT::PKG_PATH}/usr/lib/clang/*/lib/darwin"].first
      rpath = "-Wl,-rpath,#{ubsan_libdir}"
    end

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", *(rpath if OS.mac?),
                   "-lgme", "-o", "test", *ENV.cflags.to_s.split
    system "./test"
  end
end
