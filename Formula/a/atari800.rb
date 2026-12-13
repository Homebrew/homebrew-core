class Atari800 < Formula
  desc "Atari 8-bit machine emulator"
  homepage "https://atari800.github.io/"
  url "https://github.com/atari800/atari800/releases/download/ATARI800_7_3_0/atari800-7.3.0-src.tgz"
  sha256 "2f9e2852ee9059f7328e299e2e1be6fbf4e14b1e6d7f2a765e5959374bca972a"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^ATARI800[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "4aedcda7e20a79c9ae35282b994443d10004369a95a4e6367ff19e20cf98d79c"
    sha256 cellar: :any, arm64_golden_gate: "507d3f66df9b2805f5ba56fcab8bac48931b17d9f1c8353ca220b635f1bef266"
    sha256 cellar: :any, arm64_tahoe:       "577b92d4f2346fe6bc91d3e3aac275fe297cf688284dad099b9b09e324d9e7f2"
    sha256 cellar: :any, arm64_sequoia:     "ebd627c9317c16d84a42e72b216d13dac26cbc658fa755b4dce2c786215949cf"
    sha256 cellar: :any, arm64_linux:       "8768089ac5a412eeb63a5a430fea692e72f5f22012cb12299e37ed1e9eb97238"
    sha256 cellar: :any, x86_64_linux:      "69a159e6c963add3f5cf2a31fd2edafedc7e4896e34a342f8e113ea10f776500"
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
