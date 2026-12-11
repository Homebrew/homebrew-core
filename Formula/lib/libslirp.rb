class Libslirp < Formula
  desc "General purpose TCP-IP emulator"
  homepage "https://gitlab.freedesktop.org/slirp/libslirp"
  url "https://gitlab.freedesktop.org/slirp/libslirp/-/archive/v4.9.8/libslirp-v4.9.8.tar.gz"
  sha256 "8e6419aba575d9b35a188ae3c1f2c4ba5140469100823561122bd890e5b94bae"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b88dac555f6c145499141c808de193d097534db441c9f5a2e15753025d7fb93e"
    sha256 cellar: :any, arm64_golden_gate: "bb0662251728f4cac29972e3b945fb5b4fa3e7107a4de9d6e4b0e532e69da041"
    sha256 cellar: :any, arm64_tahoe:       "9e791fd4060dc2788a3da7f205d2b79fb10f9c5fa42b828345e77226e2d638e8"
    sha256 cellar: :any, arm64_sequoia:     "a0ff32fc144e61121d82b7851596ee72fd2aac2582a750b838013333bafc0f9e"
    sha256 cellar: :any, arm64_linux:       "78dd5b6101bc34b7d2d78c306f9facce0f4a3b1df42ca520e97d40581b228680"
    sha256 cellar: :any, x86_64_linux:      "061126ece5347abd4d2d383ba5f3c25ac20c5a89b5d668ab7992c3e94e33b4a7"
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
