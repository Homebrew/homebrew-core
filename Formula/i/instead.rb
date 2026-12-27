class Instead < Formula
  desc "Interpreter of simple text adventures"
  homepage "https://instead.hugeping.ru/"
  url "https://github.com/instead-hub/instead/releases/download/3.6.1/instead_3.6.1.tar.gz"
  sha256 "6b3a52d25acf1d912c88d010552bc860bd90f056fed33dc25ed71be4db4e1223"
  license "MIT"

  bottle do
    manifest_sha256 "64a979382679bc4478896b8e3a0ca972c6c9a97ea50b6cef2e56862d144e0b81"
    sha256 arm64_golden_gate: "3d6a39fd9a943a282c39189aa47598ac38ee57f691a3d87c83ddf4c31adceb9c"
    sha256 arm64_tahoe:       "207313c89f4616991b490f2133b6e2c4785f531936bfc3c19b8db5e48a207418"
    sha256 arm64_sequoia:     "7b95a364dd29ba200e15b08ea42450b3b1565d2563976619a380e6a77d4f7dfd"
    sha256 arm64_linux:       "ff4bd8eb0de197475a1b068aa5d0c08a58e0590667e387f2dbda1e28af82e938"
    sha256 x86_64_linux:      "42f936e14193b1d2a2130f115116b09b6c13ae26b3f978decb913ad57486d15c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "luajit"
  depends_on "sdl3"
  depends_on "sdl3_image"
  depends_on "sdl3_mixer"
  depends_on "sdl3_ttf"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DWITH_LUAJIT=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/instead -h 2>&1")
  end
end
