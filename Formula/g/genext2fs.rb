class Genext2fs < Formula
  desc "Generates an ext2 filesystem as a normal (non-root) user"
  homepage "https://genext2fs.sourceforge.net/"
  url "https://github.com/bestouff/genext2fs/archive/refs/tags/v1.7.1.tar.gz"
  sha256 "291c4370699a36082db4908613e846a5f09516eac0b34e15c4092e82cffa1881"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "e1e89bfec3c3bcccfc3f4879dbeee06e936700e0557752efa6d92af7925eeb19"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "57ae3accf3d3d4abf22b2d9469a17e5433b29224e2a8e5de445a0b60f5aea534"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f459dd7082bc75800ea493d218eaabf3353532c44e0197f17fc5662ea718b77c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c895248a0a7207e9fafeac88bb762a2ec7f59d43a3d1e7d1e842f1d8012af744"
    sha256 cellar: :any,                 arm64_linux:       "15b2d83d3ae599d60cc65632e662eb9754918d78a0c2eddf5bdfe107c83485ee"
    sha256 cellar: :any,                 x86_64_linux:      "bd5b6dceb8b1937724fcf4d0c70356546c175005dc3c31d399ec2855ec17f8a9"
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
