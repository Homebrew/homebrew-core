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
    manifest_sha256 "3a31f875e30b06ae0de7a778cd0fef8d49bb332464f26678e06257f8910bef26"
    sha256 cellar: :any, arm64_golden_gate: "ed45f0c181e22a88b5563fe10a84eca6fb90fa72f54c2057d32bb51dbb2132a0"
    sha256 cellar: :any, arm64_tahoe:       "513fd80a895a1a0e4198db1cb174bc3e93f76338a01a98302eb06fc3d0663d8d"
    sha256 cellar: :any, arm64_sequoia:     "3d43e8dcfde37a344d59125d92ef9edb5e9cdd922691753ff5f3d7d3702af07a"
    sha256 cellar: :any, arm64_linux:       "0ee41d622c6221816f11a36a467f702088cf76fcd211b0d253e99e4e25474efe"
    sha256 cellar: :any, x86_64_linux:      "0dc3b979de1e45f44e11d53fea6e4185d049fb91826a7d5f87cb4a2c2e526d7a"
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
