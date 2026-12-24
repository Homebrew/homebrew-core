class Genext2fs < Formula
  desc "Generates an ext2 filesystem as a normal (non-root) user"
  homepage "https://genext2fs.sourceforge.net/"
  url "https://github.com/bestouff/genext2fs/archive/refs/tags/v1.7.3.tar.gz"
  sha256 "16ab2c85e7b351946d6f14dc6b94389e313f4526cb653ec56d4c323182a9448d"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "9cf2a1477d0e1986f8c492c21c612240778c2f4f6bee29f590adb938b0503286"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d45df9f32f7ea7c377979768943d1a34d7e0cb396a8d9f24032a3e396d8e26e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c5ee6c669b5c81595f92ab6eb7b2b2c93996c190c09c1e123bec7ae394f01f53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ff08296cd78f9d6f6e321f62cc294bbfa7d16e560b1aaa5be471827d76958dc"
    sha256 cellar: :any,                 arm64_linux:       "260626fc1a8138864b43d8f0782b672c02ba80aed3ba0f162038c1a7f9feb2fe"
    sha256 cellar: :any,                 x86_64_linux:      "6167e1934857ca99f1676276f3ace941bfce7e63cadd0c26f6628c0acc84793a"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-debug",
                          "--disable-dependency-tracking",
                          "--disable-silent-rules",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    rootpath = testpath/"img"
    (rootpath/"foo.txt").write "hello world"
    system bin/"genext2fs", "--root", rootpath,
                               "--block-size", "4096",
                               "--size-in-blocks", "100",
                               "#{testpath}/test.img"
  end
end
