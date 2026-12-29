class Lasso < Formula
  desc "Library for Liberty Alliance and SAML protocols"
  homepage "https://lasso.entrouvert.org/"
  url "https://dev.entrouvert.org/releases/lasso/lasso-2.9.0.tar.gz"
  sha256 "63816c8219df48cdefeccb1acb35e04014ca6395b5263c70aacd5470ea95c351"
  license "GPL-2.0-or-later"
  revision 7

  livecheck do
    url :homepage
    regex(/href=.*?lasso[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ea327e6d1e45f78d4e802da64ebf73bb24389f9b66f3b71c775566e67fc1a61f"
    sha256 cellar: :any, arm64_golden_gate: "8950d06080259236f1ff9403e64f151604528ee347a3cc456c9278ce79035bfa"
    sha256 cellar: :any, arm64_tahoe:       "4d5dc8ae4dbb0eda8fa7974ae1ed42d09e13d042072af4efe1a14a9da2b42db2"
    sha256 cellar: :any, arm64_sequoia:     "4ac1a2cfc5bfb22d67533e1502e86c0b83c0bd1fede662d8b357fa802976f4f4"
    sha256 cellar: :any, arm64_linux:       "1f5078d0ebf95f35a70253ca9964e91bfb3a8120c993581b9808b90c7ca5556a"
    sha256 cellar: :any, x86_64_linux:      "428ba73ddbfc0f34865f8e373d8fe100ae09efda1f51c3e36ab828e20f5e3ae0"
  end

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "libxml2"
  depends_on "libxmlsec1"
  depends_on "openssl@4"

  uses_from_macos "python" => :build
  uses_from_macos "libxslt"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV["PYTHON"] = which("python3")

    system "./configure", "--disable-silent-rules",
                          "--disable-java",
                          "--disable-perl",
                          "--disable-php5",
                          "--disable-php7",
                          "--disable-python",
                          "--with-pkg-config=#{ENV["PKG_CONFIG_PATH"]}",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <lasso/lasso.h>

      int main() {
        return lasso_init();
      }
    C
    system ENV.cc, "test.c",
                   "-I#{formula_opt_include("glib")}/glib-2.0",
                   "-I#{formula_opt_lib("glib")}/glib-2.0/include",
                   "-I#{formula_opt_include("libxml2")}/libxml2",
                   "-I#{formula_opt_include("libxmlsec1")}/xmlsec1",
                   "-L#{lib}", "-llasso", "-o", "test"
    system "./test"
  end
end
