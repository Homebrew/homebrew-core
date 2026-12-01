class Nip4 < Formula
  desc "Image processing spreadsheet"
  homepage "https://github.com/libvips/nip4"
  url "https://github.com/libvips/nip4/releases/download/v9.2.3/nip4-9.2.3.tar.xz"
  sha256 "31fab6ef584e8c273a5983e42c4902014f4d9fa45fb3f704e9d6839bbdad008a"
  license "GPL-2.0-or-later"
  head "https://github.com/libvips/nip4.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "51b203eceeb97869f043f9a590a827906cdb85f76cb06a530bab14dc7ce62119"
    sha256 cellar: :any, arm64_golden_gate: "3930c9575d294ce5516f0f7059d6e3341e0bf524a1db3ebc00ccaf83ee3ba261"
    sha256 cellar: :any, arm64_tahoe:       "f025cae2de742d2ecd0c58a782b31795e4f6b1c496afb0caf09d9cacd124fdb5"
    sha256 cellar: :any, arm64_sequoia:     "9829a3c46b85a57c0ba0c21d7588c15ec115f73a71d4c6bb1bf7d36fe786b5a1"
    sha256 cellar: :any, arm64_linux:       "b28155d0d8e77ccb5679bc9bee360b9caf8a23fe5d9d1453221437e4bf72202e"
    sha256 cellar: :any, x86_64_linux:      "2fa26ae362a93da77b460500bc848a7ddb3949cc430d83ef6e5c2add2ff7e745"
  end

  depends_on "bison" => :build
  depends_on "flex" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "graphene"
  depends_on "gsl"
  depends_on "gtk4"
  depends_on "hicolor-icon-theme"
  depends_on "libxml2"
  depends_on "pango"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  def install
    # Avoid running `meson` post-install script
    ENV["DESTDIR"] = "/"

    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    compile_gsettings_schemas
    update_gtk_icon_cache
  end

  test do
    assert_match version.major_minor_patch.to_s, shell_output("#{bin}/nip4 --version")

    # nip4 is a GUI application
    spawn bin/"nip4" do |_r, _w, pid|
      sleep 5
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
