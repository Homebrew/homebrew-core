class FontsEncodings < Formula
  desc "Font encoding tables for libfontenc"
  homepage "https://gitlab.freedesktop.org/xorg/font/encodings"
  url "https://xorg.freedesktop.org/archive/individual/font/encodings-1.1.0.tar.xz"
  sha256 "9ff13c621756cfa12e95f32ba48a5b23839e8f577d0048beda66c67dab4de975"
  license :public_domain

  bottle do
    rebuild 1
    manifest_sha256 "2aa950f4ed0d94b2335ad98e0d9924327454b324870dbc47ed1e637fc675f7a3"
    sha256 cellar: :any_skip_relocation, all: "c3ec040810686c6a8c631b0942bc36175325ec6cd606b8d03631a05b741b3e34"
  end

  depends_on "font-util"   => :build
  depends_on "gzip"        => :build
  depends_on "mkfontscale" => :build
  depends_on "util-macros" => :build

  deny_network_access!

  def install
    configure_args = std_configure_args + %W[
      --with-fontrootdir=#{share}/fonts/X11
    ]

    system "./configure", *configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_path_exists share/"fonts/X11/encodings/encodings.dir"
  end
end
