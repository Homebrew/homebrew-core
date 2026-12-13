class DiffPdf < Formula
  desc "Visually compare two PDF files"
  homepage "https://vslavik.github.io/diff-pdf/"
  url "https://github.com/vslavik/diff-pdf/releases/download/v0.5.3/diff-pdf-0.5.3.tar.gz"
  sha256 "dc4004fe1199eebf381b5e0f2a60b6b59ff73434730e4f0aae1e0d02fa171b98"
  license "GPL-2.0-or-later"
  revision 2

  # Releases are created as GitHub pre-releases and promoted later
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dff29e4ef777b7c2b81fa6265b97843816fe2e0eac99fe9125b0d93b9b596dfb"
    sha256 cellar: :any, arm64_golden_gate: "c4fecdb120990a98efa3f83233c4bcc70ea75ce41143071dabea15252c12a54f"
    sha256 cellar: :any, arm64_tahoe:       "29e66a953b56676326c105a1da416d022fabf273ff77ef679984a714e4dcff98"
    sha256 cellar: :any, arm64_sequoia:     "4e854e11a5797b2ff1b5971e60b997c2bd2e1529f75571d544699280fe2e52f1"
    sha256 cellar: :any, arm64_linux:       "6f62809b55dee9b7c6bb1b0c00bf70314cc7a66594fd18c65301f85ddb791446"
    sha256 cellar: :any, x86_64_linux:      "c9e677907b110eb23ccb0f95de28eb1f49d7f7f3f1512502df288d4bc32e0294"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "glib"
  depends_on "poppler"
  depends_on "wxwidgets"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    wxwidgets = dep("wxwidgets").to_formula
    wx_config = wxwidgets.opt_bin/"wx-config-#{wxwidgets.version.major_minor}"
    system "./configure", "--disable-silent-rules", "--with-wx-config=#{wx_config}", *std_configure_args
    system "make", "install"
  end

  test do
    testpdf = test_fixtures("test.pdf")
    system bin/"diff-pdf", "--output-diff=no_diff.pdf", testpdf, testpdf
    assert_path_exists testpath/"no_diff.pdf"
  end
end
