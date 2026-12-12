class Libxkbcommon < Formula
  desc "Keyboard handling library"
  homepage "https://xkbcommon.org/"
  url "https://github.com/xkbcommon/libxkbcommon/archive/refs/tags/xkbcommon-1.13.3.tar.gz"
  sha256 "b50339154ec5351fe985cfa874cd3367e1e656b2688a1f23f3ed856fbb94d6f2"
  license "MIT"
  compatibility_version 1
  head "https://github.com/xkbcommon/libxkbcommon.git", branch: "master"

  bottle do
    manifest_sha256 "2636da7ee6f81767e56f436986879122fd49d86102dc4101e58659fff1b8eb2d"
    sha256 arm64_golden_gate: "ee438d6dcaf55eb67c8d4bd379cb7cad5cb69a4472a561b465ab992aaba587e1"
    sha256 arm64_tahoe:       "259dd6f36eef265f514cbcf75f5759d1fe0202fe0c65c02d08cebe2b27e33c09"
    sha256 arm64_sequoia:     "6d7bf393a69e213042eb2ee97c09745a7ea9a13681101b031412999ecf15bcb3"
    sha256 arm64_linux:       "1761fa8baf4e67d52701fbf129e67583e7e0376a00b0ea55b7c241919b0b4b0f"
    sha256 x86_64_linux:      "b24596eaf9a29275712c1d0b8676f7e87f152325656dd37afd79bf01595f815a"
  end

  depends_on "bison" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "libxcb"
  depends_on "xkeyboard-config" => :no_linkage

  uses_from_macos "libxml2"

  deny_network_access!

  def install
    args = %W[
      -Denable-wayland=false
      -Denable-x11=true
      -Denable-docs=false
      -Dxkb-config-root=#{HOMEBREW_PREFIX}/share/X11/xkb
      -Dx-locale-root=#{HOMEBREW_PREFIX}/share/X11/locale
    ]

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <xkbcommon/xkbcommon.h>
      int main() {
        return (xkb_context_new(XKB_CONTEXT_NO_FLAGS) == NULL)
          ? EXIT_FAILURE
          : EXIT_SUCCESS;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lxkbcommon",
                   "-o", "test"
    system "./test"
  end
end
