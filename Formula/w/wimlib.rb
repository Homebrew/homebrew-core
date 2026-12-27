class Wimlib < Formula
  desc "Library to create, extract, and modify Windows Imaging files"
  homepage "https://wimlib.net/"
  url "https://wimlib.net/downloads/wimlib-1.14.5.tar.gz"
  sha256 "84221a3abd5b91228f15f8e6065c335a336237b5738197b75bf419eea561a194"
  license "GPL-3.0-or-later"
  revision 4

  livecheck do
    url "https://wimlib.net/downloads/"
    regex(/href=.*?wimlib[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "067c98d293e0686da3f6decc809e987e2e04ae5f7930bd0c04653509fdf7dabf"
    sha256 cellar: :any, arm64_golden_gate: "9d2731073bb69924b924592f344bf61bbc757888a7573faf5687ad6cf528da5d"
    sha256 cellar: :any, arm64_tahoe:       "f997fd3e2319156056aa39ef0ace27864389243b32b34437f62df99455d9dcd5"
    sha256 cellar: :any, arm64_sequoia:     "4be129d71302fe555ce10513ae20e18c638aa4e349766e698ca93976b10f3615"
    sha256 cellar: :any, arm64_linux:       "c611e30cec1a1d15a9e0a5bfc09dd2c87f70d47a11ecf393af3f4d3ddff31006"
    sha256 cellar: :any, x86_64_linux:      "fa3310d2dc0ba881b7af1fc0623746df73253e8c7520bbaf347554d28dec3f2b"
  end

  depends_on "pkgconf" => :build

  on_linux do
    depends_on "libfuse"
    depends_on "ntfs-3g"
  end

  deny_network_access!

  def install
    args = %w[--disable-silent-rules]
    args += %w[--without-fuse --without-ntfs-3g] if OS.mac?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    # make a directory containing a dummy 1M file
    mkdir("foo")
    size = if OS.mac?
      "1m"
    else
      "1M"
    end
    system "dd", "if=/dev/random", "of=foo/bar", "bs=#{size}", "count=1"
    # capture an image
    ENV.append "WIMLIB_IMAGEX_USE_UTF8", "1"
    system bin/"wimcapture", "foo", "bar.wim"
    assert_path_exists testpath/"bar.wim"

    # get info on the image
    system bin/"wiminfo", "bar.wim"
  end
end
