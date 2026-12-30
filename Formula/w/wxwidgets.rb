class Wxwidgets < Formula
  desc "Cross-platform C++ GUI toolkit"
  homepage "https://www.wxwidgets.org"
  url "https://github.com/wxWidgets/wxWidgets/releases/download/v3.4.0/wxWidgets-3.4.0.tar.bz2"
  sha256 "e23668b201f7be4379db70006e307414657a1739300c3720f5915947533031f9"
  license "LGPL-2.0-or-later" => { with: "WxWindows-exception-3.1" }
  compatibility_version 4
  head "https://github.com/wxWidgets/wxWidgets.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
    regex(/^v?(\d+\.\d*[02468](?:\.\d+)*)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "6e1045963c87f02e918c6342fd8f602345c14fab3541df81ce105b41273f0206"
    sha256 cellar: :any, arm64_golden_gate: "4f9443b09e254350ee068f32343cdbea8639c00dec460a6c90381f17c3f15a9c"
    sha256 cellar: :any, arm64_tahoe:       "5293e4ccbc24bb664485ae3cd80be5cfd24fab5ddf2c4f0a8bccd2afc0393969"
    sha256 cellar: :any, arm64_sequoia:     "498cf07e8968063538e3746ea0b63d9c6f12d49a7afc846b2126b566fd56a5c8"
    sha256 cellar: :any, arm64_linux:       "d84e9fa9b75f629398562393dc6ae77f6b996c4ac374acb477ac9bdec04df710"
    sha256 cellar: :any, x86_64_linux:      "02b2647298dee7083ff791ed45b3632874ffdc549dba3658789f8aa404a584d6"
  end

  depends_on "pkgconf" => :build
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "libtiff"
  depends_on "pcre2"
  depends_on "webp"

  uses_from_macos "expat"

  on_linux do
    depends_on "at-spi2-core"
    depends_on "cairo"
    depends_on "fontconfig"
    depends_on "gdk-pixbuf"
    depends_on "glib"
    depends_on "gtk+3"
    depends_on "libglvnd"
    depends_on "libsm"
    depends_on "libx11"
    depends_on "libxkbcommon"
    depends_on "libxtst"
    depends_on "libxxf86vm"
    depends_on "pango"
    depends_on "wayland"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove all bundled libraries excluding `nanosvg` which isn't available as formula
    rm_r(Dir["3rdparty/*"] - ["3rdparty/nanosvg"])
    %w[expat jpeg png tiff zlib].each { |l| rm_r(buildpath/"src"/l) }

    args = [
      "--enable-clipboard",
      "--enable-controls",
      "--enable-dataviewctrl",
      "--enable-display",
      "--enable-dnd",
      "--enable-graphics_ctx",
      "--enable-svg",
      "--enable-webviewwebkit",
      "--with-expat",
      "--with-libjpeg",
      "--with-libpng",
      "--with-libtiff",
      "--with-libwebp",
      "--with-opengl",
      "--with-zlib",
      "--disable-tests",
      "--disable-precomp-headers",
      # This is the default option, but be explicit
      "--disable-monolithic",
    ]

    if OS.mac?
      # Set with-macosx-version-min to avoid configure defaulting to 10.5
      args << "--with-macosx-version-min=#{MacOS.version}"
      args << "--with-osx_cocoa"
      args << "--with-libiconv"
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"

    # wx-config should reference the public prefix, not wxwidgets's keg
    # this ensures that Python software trying to locate wxpython headers
    # using wx-config can find both wxwidgets and wxpython headers,
    # which are linked to the same place
    inreplace bin/"wx-config", prefix, HOMEBREW_PREFIX

    # For consistency with the versioned wxwidgets formulae
    bin.install_symlink bin/"wx-config" => "wx-config-#{version.major_minor}"
    (share/"wx"/version.major_minor).install share/"aclocal", share/"bakefile"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <wx/string.h>
      #include <iostream>

      int main() {
        std::cout << wxString::FromUTF8("homebrew").Upper().ToStdString();
      }
    CPP
    flags = shell_output("#{bin}/wx-config --cxxflags --libs base").split
    system ENV.cxx, "test.cpp", "-o", "test", *flags
    assert_equal "HOMEBREW", shell_output("./test")
  end
end
