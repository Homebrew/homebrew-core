class Ezstream < Formula
  desc "Client for Icecast streaming servers"
  homepage "https://icecast.org/ezstream/"
  url "https://ftp.osuosl.org/pub/xiph/releases/ezstream/ezstream-1.1.0.tar.gz"
  mirror "https://mirror.csclub.uwaterloo.ca/xiph/releases/ezstream/ezstream-1.1.0.tar.gz"
  sha256 "3b6b2292339a4857ce2db6586f15b1f62875f862a43ad5400c53766578b8c10c"
  license "GPL-2.0-only"

  livecheck do
    url "https://ftp.osuosl.org/pub/xiph/releases/ezstream/?C=M&O=D"
    regex(%r{href=(?:["']?|.*?/)ezstream[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "800f1a01e6eda65d4abde9e7809c57c10b8fce06e227321c91a97e309d225c82"
    sha256 cellar: :any, arm64_golden_gate: "9dbbae8908379162140e13f056d7b1bf786271b01e07cbd5dda9d2bcfa26d0f3"
    sha256 cellar: :any, arm64_tahoe:       "df4fc73a53131db5cc51e5fa377cfc2522cc8003c3a36080b2ff4eb518ccb3a7"
    sha256 cellar: :any, arm64_sequoia:     "e0462a7b69471a5b52dfcd8bbc332dc6c839bbfbc75fff7d6327fafd1c9a8cab"
    sha256 cellar: :any, arm64_linux:       "4b4200a989f160ddd11c086ab1ac5f735556c516a9060628e4fdb42202d79c78"
    sha256 cellar: :any, x86_64_linux:      "eefce708e79d5426eeaa655f2692040feb28b41417e6ce3e516761e1460524d2"
  end

  head do
    url "https://gitlab.xiph.org/xiph/ezstream.git", branch: "develop"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "gettext" => :build
    depends_on "libtool" => :build
  end

  depends_on "check" => :build
  depends_on "pkgconf" => :build
  depends_on "libshout"
  depends_on "taglib"

  uses_from_macos "libxml2"

  deny_network_access!

  def install
    system "autoreconf", "--verbose", "--install", "--force" if build.head?
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.m3u").write test_fixtures("test.mp3").to_s
    system bin/"ezstream", "-s", testpath/"test.m3u"
  end
end
