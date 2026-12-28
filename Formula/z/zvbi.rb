class Zvbi < Formula
  desc "Vertical Blanking Interval (VBI) decoding library"
  homepage "https://github.com/zapping-vbi/zvbi"
  url "https://github.com/zapping-vbi/zvbi/archive/refs/tags/v0.2.47.tar.gz"
  sha256 "e993da38cd10519e0f04b9b2d7ea39893078cc17459684b4fa01d8d19fff883a"
  license "GPL-2.0-or-later"
  head "https://github.com/zapping-vbi/zvbi.git", branch: "main"

  bottle do
    manifest_sha256 "5a3c4ece92ae640062c45a8c77a09470e21b6ae287ad6e4a0c60f81d0beb3760"
    sha256 cellar: :any, arm64_golden_gate: "dc7a694a29ba60cc23526692cb7b0de37172456bf4d3691adf2782c3bc134763"
    sha256 cellar: :any, arm64_tahoe:       "f79e40135eff8254730ed59a350c148789610da04c282676a49ba150fa785296"
    sha256 cellar: :any, arm64_sequoia:     "e318ab279993109aee0bf6d5a7e1db119a2b6c395152c572fc9e634dabc8105f"
    sha256               arm64_linux:       "b42c46aa7621db632150ecc0e5f25ff85e32a8203b75020aa24b9d1a54a0e5e8"
    sha256               x86_64_linux:      "22b4ebdad8a9d9db662c89d433acf1d1e3e04668326ec8bec4303423a5dc9ebf"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "gettext" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libpng"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <libzvbi.h>
      #include <stdio.h>

      int main() {
        unsigned int major, minor, micro;
        vbi_version(&major, &minor, &micro);
        printf("%u.%u.%u\\n", major, minor, micro);

        vbi_decoder *dec = vbi_decoder_new();
        if (!dec) {
          fprintf(stderr, "vbi_decoder_new failed\\n");
          return 1;
        }
        vbi_decoder_delete(dec);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lzvbi", "-I#{include}", "-o", "test"
    assert_match version.to_s, shell_output("./test")
  end
end
