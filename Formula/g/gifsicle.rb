class Gifsicle < Formula
  desc "GIF image/animation creator/editor"
  homepage "https://www.lcdf.org/gifsicle/"
  url "https://www.lcdf.org/gifsicle/gifsicle-1.100.tar.gz"
  sha256 "abc59ee738c8c09d97a5b5e473d00cb43316dbe4af941c4c2840e32ca01df386"
  license "GPL-2.0-only"

  livecheck do
    url :homepage
    regex(/href=.*?gifsicle[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5f5b5a469aff3f512ecb36d5f1589dfcb01f8f39c5a96f8551017d27a85194ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d803bd7f04cd82c5d9a6e6d76c880d6b19165ea9aa681bea63fd7b7125c779f4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8b8be94ba61052f3f48193cfa188490e2e95ea8e5adb74aed995ae88b401856"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e97afcc9f713cdf4ab400e15ad96cc8f89b75fc6f61a98e136ab91833d2d0c9a"
    sha256 cellar: :any,                 arm64_linux:       "a9882009f05e438264b43de6f1e41b9bb41ce6f0a2a4b4ecaee843b3fbb8b388"
    sha256 cellar: :any,                 x86_64_linux:      "08fc611d8f787f17ba04a1c06ce80262eaaee3870d754f595e4856267f257054"
  end

  head do
    url "https://github.com/kohler/gifsicle.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  deny_network_access!

  def install
    args = %W[
      --disable-dependency-tracking
      --prefix=#{prefix}
      --disable-gifview
    ]

    system "./bootstrap.sh" if build.head?
    system "./configure", *args
    system "make", "install"
  end

  test do
    system bin/"gifsicle", "--info", test_fixtures("test.gif")
  end
end
