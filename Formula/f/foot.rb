class Foot < Formula
  desc "Fast, lightweight and minimalistic Wayland terminal emulator"
  homepage "https://codeberg.org/dnkl/foot"
  url "https://codeberg.org/dnkl/foot/releases/download/1.29.0/foot-1.29.0.tar.gz"
  sha256 "492c4017de59ccd6a49601e4b706274d24359a8e7b9afe3d70a0ec089f9b2fa0"
  license "MIT"

  bottle do
    manifest_sha256 "1a0a5726bbfe0e78e323b40a016986b5415506623a46e22fbf8d376a624cc72b"
    sha256 cellar: :any, arm64_linux:  "80e406ccfaa7a7591494d811bfbb992834a2fabbf2d505ecbc0147907f725eaa"
    sha256 cellar: :any, x86_64_linux: "309353ab1f3a84382efe7ffcbd7350f5de68689f36fa046f5cc5675931256c12"
  end

  depends_on "cmake" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "scdoc" => :build
  depends_on "tllist" => :build
  depends_on "wayland-protocols" => :build

  depends_on "fcft"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "libxkbcommon"
  depends_on :linux
  depends_on "pixman"
  depends_on "utf8proc"
  depends_on "wayland"

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dterminfo-base-name=foot-extra", "-Ddocs=enabled", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    config_dir = testpath/".config/foot"
    config_file = config_dir/"foot.ini"

    mkdir_p config_dir

    config_file.write <<~INI
      [cursor]
      style=blok
    INI

    assert_match(
      /blok: not one of 'block', 'underline', 'beam'/,
      shell_output("#{bin}/foot --check-config 2>&1", 230),
    )

    rm(config_file)
    config_file.write <<~INI
      [cursor]
      style=block
    INI

    assert_empty shell_output("#{bin}/foot --check-config")
  end
end
