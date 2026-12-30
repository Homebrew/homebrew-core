class Atari800 < Formula
  desc "Atari 8-bit machine emulator"
  homepage "https://atari800.github.io/"
  url "https://github.com/atari800/atari800/releases/download/ATARI800_7_3_2/atari800-7.3.2-src.tgz"
  sha256 "e85dacd435fef64e608975fa3e5ec1128b767353b80f0fa24f80fb16373ce85c"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^ATARI800[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "089ef5812c3b9dfb380a93a482687d2868a7622d9a32a53f7795e8e4af6dcefe"
    sha256 cellar: :any, arm64_golden_gate: "74e525a91b4c00d45a58f8e295e8c34a57da9f67b147f6d85e5f981f1887a9a3"
    sha256 cellar: :any, arm64_tahoe:       "584534b8556c8e9d21b903739873c4b526a1d25c1baf4138e5b07a3d40518f7b"
    sha256 cellar: :any, arm64_sequoia:     "8a6f3223ba050ce3f0168ec88cacaaa319cbb761a1495693ea5ffc0e29536215"
    sha256 cellar: :any, arm64_linux:       "93478e8bdb62b042215cc1d32dfa762a9e79654949ee98b35202c614d2c20b55"
    sha256 cellar: :any, x86_64_linux:      "2eb5834c41fa382f04a590b29a84bccd5e5c6bc2f979254b0ae21f5ff83f7c18"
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
