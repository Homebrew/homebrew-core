class Vipsdisp < Formula
  desc "Viewer for large images"
  homepage "https://github.com/libvips/vipsdisp"
  url "https://github.com/libvips/vipsdisp/releases/download/v4.2.1/vipsdisp-4.2.1.tar.xz"
  sha256 "885a12971eeb9f963cfcb3141c43b8f5e08836d8dcba2d97b7c5cce3b1b5ad70"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "7c68015da64d611895b3e13bf83caf7a9f15786f320c0bbda68d41772a872dbf"
    sha256 cellar: :any, arm64_golden_gate: "c0672330977ae1bd8b35837d1ee43de83989cdf3fca3d0c50544a4f7186e733e"
    sha256 cellar: :any, arm64_tahoe:       "eab72a3e8e688dbb0acd6a4fdf9e67c15f1bf95e68765fb19baa8d96ca380758"
    sha256 cellar: :any, arm64_sequoia:     "654d44f946cb108a9348e60250aa2bb3bcdf316d153d2db5716251f8f112b963"
    sha256 cellar: :any, arm64_linux:       "818bdcc3d07cbe577cb2029a8bde434061677ca1d9ca3f1cc2ae6c3c8babb217"
    sha256 cellar: :any, x86_64_linux:      "47c9a0572289aceef40e12732991f0dc97052d3839f17f7436eb5e9ee94aa6be"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cairo"
  depends_on "glib"
  depends_on "gtk4"
  depends_on "hicolor-icon-theme"
  depends_on "pango"
  depends_on "vips"

  deny_network_access!

  def install
    # ensure that we don't run the meson post install script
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
    system bin/"vipsdisp", "--help"
  end
end
