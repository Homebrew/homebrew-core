class Atari800 < Formula
  desc "Atari 8-bit machine emulator"
  homepage "https://atari800.github.io/"
  url "https://github.com/atari800/atari800/releases/download/ATARI800_7_3_1/atari800-7.3.1-src.tgz"
  sha256 "61b53aa27a0b8bf58ca8c1065e4494dd643687d54471aac8913030ae98761c13"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^ATARI800[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "01ce63af4360194863a34c3c57534ad78e61dd7e14524d38c2da4a52b4b31967"
    sha256 cellar: :any, arm64_golden_gate: "9378f75ab5e58b3b09c395f6676d93caa40d39400758c2478b483c36af2cb769"
    sha256 cellar: :any, arm64_tahoe:       "862041c8d8993970b4ba348d5a41189f452faf3a9b9c60d35541a669a7b6947a"
    sha256 cellar: :any, arm64_sequoia:     "bfad143f74dbfd6d8c7803ec06685631e65d06c560596403907d3a1c905e18ce"
    sha256 cellar: :any, arm64_linux:       "0a1bf8ada340e85540bb4d19aa7aa87366c71683c6dcce0d387056f5e42c2d64"
    sha256 cellar: :any, x86_64_linux:      "12d79c4eaa659510e43b18b080f5d915e8005f60a1685d89640e42cc15ed7e4b"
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
