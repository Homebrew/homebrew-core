class Confuse < Formula
  desc "Configuration file parser library written in C"
  homepage "https://www.nongnu.org/confuse/manual/"
  url "https://github.com/libconfuse/libconfuse/releases/download/v3.5/confuse-3.5.tar.xz"
  sha256 "ff77758ff92298295b4db155d495d832735f53ac7bd2aecb7f0765829a579cce"
  license "ISC"
  compatibility_version 1

  bottle do
    manifest_sha256 "489d7655f379a8a33561644af630f4445e5d16cb2b397ddb81007f0a8cb69723"
    sha256 cellar: :any, arm64_golden_gate: "bdba8645a128dfaf36c9000cbe5900bfbac2633b5d0ed932bb80f95297861e4b"
    sha256 cellar: :any, arm64_tahoe:       "e934364adc45a254b20846499efafe9bfde9c3dd2d6d56fef44695c5cbc26899"
    sha256 cellar: :any, arm64_sequoia:     "4b354f6faf0bd4d7c3305986a34161ad60fe9b6060833ccb17b6c677a697ab9a"
    sha256               arm64_linux:       "45ca1caca0f5d260ef4c1d95ac1efeec85468c79271eb7e630fcf0e2b1a0186f"
    sha256               x86_64_linux:      "accb3ee595b13a0c0e6725918804313300a66b7969594415447370932fb79862"
  end

  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "check"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <confuse.h>
      #include <stdio.h>

      cfg_opt_t opts[] =
      {
        CFG_STR("hello", NULL, CFGF_NONE),
        CFG_END()
      };

      int main(void)
      {
        cfg_t *cfg = cfg_init(opts, CFGF_NONE);
        if (cfg_parse_buf(cfg, "hello=world") == CFG_SUCCESS)
          printf("%s\\n", cfg_getstr(cfg, "hello"));
        cfg_free(cfg);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lconfuse", "-o", "test"
    assert_match "world", shell_output("./test")
  end
end
