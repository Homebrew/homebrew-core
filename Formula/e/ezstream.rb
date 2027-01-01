class Ezstream < Formula
  desc "Client for Icecast streaming servers"
  homepage "https://icecast.org/ezstream/"
  url "https://ftp.osuosl.org/pub/xiph/releases/ezstream/ezstream-1.1.1.tar.gz"
  mirror "https://mirror.csclub.uwaterloo.ca/xiph/releases/ezstream/ezstream-1.1.1.tar.gz"
  sha256 "ed113c424d809d7be3a0ae885ea03fb32e64f40db74ed6145c86693a2656d556"
  license "GPL-2.0-only"

  livecheck do
    url "https://ftp.osuosl.org/pub/xiph/releases/ezstream/?C=M&O=D"
    regex(%r{href=(?:["']?|.*?/)ezstream[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "b8d7e3ac369489d16551d151233d6f1b89cce03d2c3d3bbfd9e763da53799899"
    sha256 cellar: :any, arm64_golden_gate: "635fc96dc6414292973031016dc79c3d4839c34c57fa49f32524ec432c89b66d"
    sha256 cellar: :any, arm64_tahoe:       "c79518d26d7f6ff51b1594f73c30ae971cab2d4b4dd3f33653832afd2906e17d"
    sha256 cellar: :any, arm64_sequoia:     "0538fd24ef674ecd08aef66c48c602d60a44dcabf97a50ab298e58af2064ea6c"
    sha256 cellar: :any, arm64_linux:       "11c6f210f29ce57cc9deca9929b8ce46c995e19af978e21c8c538f85a0019f31"
    sha256 cellar: :any, x86_64_linux:      "4a61fef49d02770991cb957d9b637ad7a6ae69b0d11b7ee7e7a2282c02f76ac4"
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
