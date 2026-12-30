class Xroar < Formula
  desc "Dragon and Tandy 8-bit computer emulator"
  homepage "https://www.6809.org.uk/xroar/"
  url "https://www.6809.org.uk/xroar/dl/xroar-1.13.1.tar.gz"
  sha256 "75251696df8053d2fd6c02c30fc6f02506f074dbf9cc2fc6eaf2183a3739be7c"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "3c3e76075a76222727c2af2131c5a8f24d865486009b44fa51dc078d13765b37"
    sha256 cellar: :any, arm64_golden_gate: "563d45c6389d3d04b11ab59026582c2647a409f47508aa2966b9245e261d3d68"
    sha256 cellar: :any, arm64_tahoe:       "660b4e2af1a393d2087da5924fa627c07447c96178f3391612eea758eb375fc1"
    sha256 cellar: :any, arm64_sequoia:     "fba2495a5384abeae463ae551da020247082b01d46dca2101704ebce290596d2"
    sha256 cellar: :any, arm64_linux:       "40b6fa97b25b83c5fe19937794874ea82c3ca0b202369a748c316412ae387510"
    sha256 cellar: :any, x86_64_linux:      "fabe25d5bb333ca2fff97b2378b43171f9eccbdbc381b47d25417b4fc6f5fcf8"
  end

  head do
    url "https://www.6809.org.uk/git/xroar.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
    depends_on "texinfo" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libpng"
  depends_on "libsndfile"
  depends_on "sdl2-compat"

  on_linux do
    depends_on "alsa-lib"
    depends_on "libglvnd"
    depends_on "pulseaudio"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    # Keep SDL3 from being selected through sdl2-compat's transitive dependency.
    system "./configure", "--disable-silent-rules", "--without-x", "--with-sdl2", *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{bin}/xroar -config-print")

    assert_match(/machine dragon32/, output)
    assert_match(/machine dragon64/, output)
    assert_match(/machine tano/, output)
    assert_match(/machine dragon200e/, output)
    assert_match(/machine coco/, output)
    assert_match(/machine cocous/, output)
    assert_match(/machine coco2b/, output)
    assert_match(/machine coco2bus/, output)
    assert_match(/machine coco3/, output)
    assert_match(/machine coco3p/, output)
    assert_match(/machine mx1600/, output)
    assert_match(/machine mc10/, output)
    assert_match(/machine alice/, output)
  end
end
