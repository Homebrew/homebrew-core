class Genext2fs < Formula
  desc "Generates an ext2 filesystem as a normal (non-root) user"
  homepage "https://genext2fs.sourceforge.net/"
  url "https://github.com/bestouff/genext2fs/archive/refs/tags/v1.7.6.tar.gz"
  sha256 "61ecc41df86c37ad6fdc5062f6ac347f0d0521c86b13689c039c3a59b3f5c84a"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "670b04b77360b3bb97e7e93f786e966d05e3c8b192805c0245839b41a9cb8a5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d69d15b6f04cb9c4d8a1dc0047cb2774c34078cb80ce86070f509a14c11efaf4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9c8322edb0aa833eb1788b7ff97278dbb408088965bcd7f5e5532304d3639df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0fad42a9f164d8ec464ce4d92251f0d56eab3a7281428ec4dd2cffad68e3e185"
    sha256 cellar: :any,                 arm64_linux:       "877b11aa6ae76380960268746428f5b9e396f8e3b657bd55c937990674345745"
    sha256 cellar: :any,                 x86_64_linux:      "42611c2e68e4d89c74a7152cd19d8d1ddc82c7a6f787359d02fe27ddfdec6d98"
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
