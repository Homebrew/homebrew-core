class Mkvtoolnix < Formula
  desc "Matroska media files manipulation tools"
  homepage "https://mkvtoolnix.download/"
  url "https://mkvtoolnix.download/sources/mkvtoolnix-104.0.tar.xz"
  mirror "https://fossies.org/linux/misc/mkvtoolnix-104.0.tar.xz"
  sha256 "8f07b39d6cea1aad029f253e0e6e6a54c0e0f3ba91bfc3b2157915630d48a62b"
  license "GPL-2.0-or-later"
  revision 1
  compatibility_version 1

  livecheck do
    url "https://mkvtoolnix.download/sources/"
    regex(/href=.*?mkvtoolnix[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "fb63c6e2c517990eb0a0de0116186c0f81b0f391319649d15c304ed45b7e080e"
    sha256 cellar: :any, arm64_golden_gate: "dd9d337cb8a39607c56400c241788bdce79987a4e2686c4d109b5eb47baf4be3"
    sha256 cellar: :any, arm64_tahoe:       "6ed1652517f2b2a6e5af7a46bbb9a27ade76f5a7d88bb21f8ae30159e508ab01"
    sha256 cellar: :any, arm64_sequoia:     "00730ff2c76969a00b541d3c6f8409f4d9a0c6f80b6e024a82a89cca2588529b"
    sha256               arm64_linux:       "b58d6925fb374846e25545251022acfb6ebc71b645fb8b28a808d67e28f9bc25"
    sha256               x86_64_linux:      "814a4e5aa69f29889e3408aa723851e5542fd70ce4344bfde49ba451f43a802e"
  end

  head do
    url "https://codeberg.org/mbunkus/mkvtoolnix.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "docbook-xsl" => :build
  depends_on "gettext" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pkgconf" => :build
  depends_on "utf8cpp" => :build
  depends_on "boost"
  depends_on "flac"
  depends_on "fmt"
  depends_on "gmp"
  depends_on "libebml"
  depends_on "libmatroska"
  depends_on "libogg"
  depends_on "libvorbis"
  depends_on "pugixml"
  depends_on "qtbase"

  uses_from_macos "libxslt" => :build
  uses_from_macos "ruby" => :build

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove bundled libraries
    rm_r(buildpath.glob("lib/*") - buildpath.glob("lib/{avilib,librmff}*"))

    # Configure script needs help with C++ standard in Boost Math
    ENV.append "CXXFLAGS", "-std=c++20"

    features = %w[flac gmp libebml libmatroska libogg libvorbis]
    extra_includes = ""
    extra_libs = ""
    features.each do |feature|
      extra_includes << "#{formula_opt_include(feature)};"
      extra_libs << "#{formula_opt_lib(feature)};"
    end
    extra_includes << "#{formula_opt_include("utf8cpp")}/utf8cpp;"
    extra_includes.chop!
    extra_libs.chop!

    system "./autogen.sh" if build.head?
    system "./configure", "--with-boost=#{formula_opt_prefix("boost")}",
                          "--with-docbook-xsl-root=#{formula_opt_prefix("docbook-xsl")}/docbook-xsl",
                          "--with-extra-includes=#{extra_includes}",
                          "--with-extra-libs=#{extra_libs}",
                          "--disable-gui",
                          *std_configure_args
    system "rake", "-j#{ENV.make_jobs}"
    system "rake", "install"
  end

  test do
    mkv_path = testpath/"Great.Movie.mkv"
    sub_path = testpath/"subtitles.srt"
    sub_path.write <<~EOS
      1
      00:00:10,500 --> 00:00:13,000
      Homebrew
    EOS

    system bin/"mkvmerge", "-o", mkv_path, sub_path
    system bin/"mkvinfo", mkv_path
    system bin/"mkvextract", "tracks", mkv_path, "0:#{sub_path}"
  end
end
