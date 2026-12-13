class SpatialiteGui < Formula
  desc "GUI tool supporting SpatiaLite"
  homepage "https://www.gaia-gis.it/fossil/spatialite_gui/index"
  url "https://www.gaia-gis.it/gaia-sins/spatialite-gui-sources/spatialite_gui-2.1.0-beta1.tar.gz"
  sha256 "ba48d96df18cebc3ff23f69797207ae1582cce62f4596b69bae300ca3c23db33"
  license "GPL-3.0-or-later"
  revision 18

  livecheck do
    url "https://www.gaia-gis.it/gaia-sins/spatialite-gui-sources/"
    regex(/href=.*?spatialite[._-]gui[._-]v?(\d+(?:\.\d+)+(?:[._-]\w+\d*)?)\.t/i)
  end

  bottle do
    manifest_sha256 "549a1a0cfc46bf29b21bedd28dcbf57ddc55bfa5d9b56959ea356965bcd2ead5"
    sha256 cellar: :any, arm64_golden_gate: "88e37ba794df7616a0a016e88527f18696df3aabfdcb4944068f3230a5c0b260"
    sha256 cellar: :any, arm64_tahoe:       "8498cbe9c44ada906ef6c2e7e428f3677538de346e0985fe9c3c4ebfd369afcc"
    sha256 cellar: :any, arm64_sequoia:     "5354b84a0cc8b317027c75d8f26f0fbea0811fe904c13574daee3f589b951b96"
    sha256 cellar: :any, arm64_linux:       "ab5eca7833992d13dddecc5f85cb0da86c4ad30a694cf6bf4833b42cabb4025a"
    sha256 cellar: :any, x86_64_linux:      "3027de6f481c68e5974621e3ef2e83282d9cb96d7dc93fe34dad7749dd3f7e7e"
  end

  depends_on "pkgconf" => :build
  depends_on "freexl"
  depends_on "geos"
  depends_on "libpq"
  depends_on "librasterlite2"
  depends_on "librttopo"
  depends_on "libspatialite"
  depends_on "libtiff"
  depends_on "libxlsxwriter"
  depends_on "libxml2"
  depends_on "lz4"
  depends_on "minizip"
  depends_on "openjpeg"
  depends_on "proj"
  depends_on "sqlite"
  depends_on "virtualpg"
  depends_on "webp"
  depends_on "wxwidgets"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Link flags for sqlite don't seem to get passed to make, which
    # causes builds to fatally error out on linking.
    # https://github.com/Homebrew/homebrew/issues/44003
    sqlite = Formula["sqlite"]
    ENV.prepend "LDFLAGS", "-L#{sqlite.opt_lib} -lsqlite3"
    ENV.prepend "CFLAGS", "-I#{sqlite.opt_include}"

    wxwidgets = dep("wxwidgets").to_formula
    wx_config = wxwidgets.opt_bin/"wx-config-#{wxwidgets.version.major_minor}"
    args = ["--with-wxconfig=#{wx_config}"]
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    # spatialite_gui has no headless mode; initialising wxWidgets needs WindowServer
    # access on macOS, which the test sandbox denies.
    assert_path_exists bin/"spatialite_gui"
    return if OS.mac?

    # Without a display, wxGTK fails to initialise after all shared libraries are loaded
    ENV.delete "DISPLAY"
    ENV.delete "WAYLAND_DISPLAY"
    output = shell_output("#{bin}/spatialite_gui 2>&1", 255)
    assert_match "Unable to initialize GTK+, is DISPLAY set properly?", output
  end
end
