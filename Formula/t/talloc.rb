class Talloc < Formula
  desc "Hierarchical, reference-counted memory pool with destructors"
  homepage "https://talloc.samba.org/"
  url "https://www.samba.org/ftp/talloc/talloc-2.6.0.tar.gz"
  sha256 "26e4cfaaf37ef924b453079fcc08ef5deb612caf6579b11fe29ebedd6f60d93d"
  license "GPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://www.samba.org/ftp/talloc/"
    regex(/href=.*?talloc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "8d5205b3c5e7fa83ba9f46262f1c84bfd396840c17ba4354681220854393cadf"
    sha256 cellar: :any, arm64_golden_gate: "8a937c7c30fde6c7998d14713ad0f4b25feb014aca884b881b68bce23208bac2"
    sha256 cellar: :any, arm64_tahoe:       "a9a507905c42973fa77900d48074b2b19e82d945b3782c10a8965fb657a3b9c7"
    sha256 cellar: :any, arm64_sequoia:     "b556469c6f25352c811f65e1a12d39a592fd3f53da2b77370e1b7744eeb384a1"
    sha256 cellar: :any, arm64_linux:       "36a5e0db51e2b52f2dfb0dfc9660309314c4f148d058d127e8199d44adf23443"
    sha256 cellar: :any, x86_64_linux:      "29e6da9b8519eef0ca3deee64b226ae423571310c39836aae299afde051f2769"
  end

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}",
                          "--disable-rpath",
                          "--without-gettext",
                          "--disable-python"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <talloc.h>
      int main()
      {
        int ret;
        TALLOC_CTX *tmp_ctx = talloc_new(NULL);
        if (tmp_ctx == NULL) {
          ret = 1;
          goto done;
        }
        ret = 0;
      done:
        talloc_free(tmp_ctx);
        return ret;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-ltalloc", "-o", "test"
    system testpath/"test"
  end
end
