class Atari800 < Formula
  desc "Atari 8-bit machine emulator"
  homepage "https://atari800.github.io/"
  url "https://github.com/atari800/atari800/releases/download/ATARI800_7_3_3/atari800-7.3.3-src.tgz"
  sha256 "c88cd104ac6895db0879c27a3c2a61278c8c3d2a54a52b405f4e57f501be8f86"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^ATARI800[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "5fd5180c164d2fec2fb3ccc296705fbc42344437f4ea29f78e8072127f0c1655"
    sha256 cellar: :any, arm64_golden_gate: "e7713b6c99d6295159bc888b8a854153527bc16308efb5824f67eda6defdd256"
    sha256 cellar: :any, arm64_tahoe:       "d132132c4d8bfefd989be035a710270dcffc0a5f012654cd7b65d3ddbee516c2"
    sha256 cellar: :any, arm64_sequoia:     "8e1dda878351d202c8f1ae162a88cad7d0143d14d9ed9c0f73fc57b3311c4d59"
    sha256 cellar: :any, arm64_linux:       "59f57ac665761630aaa64144e6d2c2fbd8db13726095fcafca4d2a465598147b"
    sha256 cellar: :any, x86_64_linux:      "bcaeee3adebda2a5de602b032b0fb9875ce24a2344369f55560d846bd2b19493"
  end

  head do
    url "https://github.com/atari800/atari800.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "libpng"
  depends_on "sdl2-compat"

  on_linux do
    depends_on "readline"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--disable-sdltest",
                          "--disable-riodevice",
                          *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make", "install"
  end

  test do
    assert_equal "Atari 800 Emulator, Version #{version}",
                 shell_output("#{bin}/atari800 -v", 3).strip
  end
end
