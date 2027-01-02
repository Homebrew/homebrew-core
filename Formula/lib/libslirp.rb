class Libslirp < Formula
  desc "General purpose TCP-IP emulator"
  homepage "https://gitlab.freedesktop.org/slirp/libslirp"
  url "https://gitlab.freedesktop.org/slirp/libslirp/-/archive/v4.9.10/libslirp-v4.9.10.tar.gz"
  sha256 "1b83709659aabb52edc5248a6fd736f5e3b876c5dd52d866d9947a163d2cdea4"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "745d581d03dead685145abbc4103a84b8c0f800d976b946fd007c00fb2c0fdc4"
    sha256 cellar: :any, arm64_golden_gate: "1cb12e1b00a586fd591519fd9c8295b28613dbe5849f2703e51a42d10eee6a41"
    sha256 cellar: :any, arm64_tahoe:       "3d9bebe5e11c931527cc6c66d61a341fe6af2e5d4c105c3027766d0912bebd2d"
    sha256 cellar: :any, arm64_sequoia:     "107d2290716564c1070e52aaa27be70ac109433d8e1e48873e2363dcc2ac08eb"
    sha256 cellar: :any, arm64_linux:       "19dee47de57e12879a3395b893223709742c579655afd6f212b788e05404dc4c"
    sha256 cellar: :any, x86_64_linux:      "402ac9b57f3dba33e2eb1344c3c4acaabbf389ab88aaad8b08fb2e0af0fd4185"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Ddefault_library=both", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <string.h>
      #include <stddef.h>
      #include <slirp/libslirp.h>
      int main() {
        SlirpConfig cfg;
        memset(&cfg, 0, sizeof(cfg));
        cfg.version = 1;
        cfg.in_enabled = true;
        cfg.vhostname = "testServer";
        Slirp* ctx = slirp_new(&cfg, NULL, NULL);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lslirp", "-o", "test"
    system "./test"
  end
end
