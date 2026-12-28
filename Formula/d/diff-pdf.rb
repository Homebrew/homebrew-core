class DiffPdf < Formula
  desc "Visually compare two PDF files"
  homepage "https://vslavik.github.io/diff-pdf/"
  url "https://github.com/vslavik/diff-pdf/releases/download/v0.6.0/diff-pdf-0.6.0.tar.gz"
  sha256 "a4e74e45bbf810951a2a7a7eeb853241e12f6c4a16945d55d216a869426900da"
  license "GPL-2.0-or-later"

  # Releases are created as GitHub pre-releases and promoted later
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a28f330ab39bca0a32d0337eae3f944992ccc639fb821f2553b0129acf509df4"
    sha256 cellar: :any, arm64_golden_gate: "1ccfafb61258af68ab9bd20f0476f39ebd5c793cfe18edc2908f7fab2a62564c"
    sha256 cellar: :any, arm64_tahoe:       "c91f69da3da2daa6b5070da2d208cdd29058d52cdf7cd1d30ab67e23a730499e"
    sha256 cellar: :any, arm64_sequoia:     "653ec761c3bd2bd9525713dd6e6a1471654ee5c340e78317b358c68ea5141ef6"
    sha256 cellar: :any, arm64_linux:       "ea25f300ced7d8f99c228b99a9063ce40beb879a2348f4bf1e49f7857d0b83d4"
    sha256 cellar: :any, x86_64_linux:      "fe5bf2077f4a6d654362873749c164e82e24ec4de86dd7ea257494dd057978a7"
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
