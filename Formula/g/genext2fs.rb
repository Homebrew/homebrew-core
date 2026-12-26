class Genext2fs < Formula
  desc "Generates an ext2 filesystem as a normal (non-root) user"
  homepage "https://genext2fs.sourceforge.net/"
  url "https://github.com/bestouff/genext2fs/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "cd7f7b0ca0fb8c6c95a108721a4d332a531478da4764940165becbe2004826d5"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "a67764b7b60e7b3bcd69fb9939b861590bc66f77eb0e5c5c11db38449e3aac54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d628204dc7676d480d42ce5761ada431d39eaaaac1c4f426704fe9fe4ffab8e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c88885b0045547a16db18120dd14c42715a49e2e52a528a55204e86287de594a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd792abc333ece579e3585c4974d09564ed50f1844c276388ca21571ae110f35"
    sha256 cellar: :any,                 arm64_linux:       "6b17e05c082710689f69ef35b4a4b9fc74059137e4c4559328d030eea7f9cd95"
    sha256 cellar: :any,                 x86_64_linux:      "0b67e9b41a39ac85f9f6839dcdaf076baf05d6ed1f98ddd8f31d5147cb07f45f"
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
