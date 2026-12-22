class GmpEcm < Formula
  desc "Elliptic Curve Method for integer factorization"
  homepage "https://gitlab.inria.fr/zimmerma/ecm"
  url "https://gitlab.inria.fr/zimmerma/ecm/-/archive/git-7.0.7/ecm-git-7.0.7.tar.gz"
  sha256 "cfc1c0745694e7b24a8a373d8e854f8ab42cff177dbd98beba3b093e3858ca8a"
  license all_of: ["GPL-3.0-or-later", "LGPL-3.0-or-later"]
  revision 1
  head "https://gitlab.inria.fr/zimmerma/ecm.git", branch: "master"

  bottle do
    manifest_sha256 "56f876a1c828d5e46bb6600790323bbd661aca0a7c854de15bfddb999bde0808"
    sha256 cellar: :any, arm64_golden_gate: "dd9d2253af093552e71db059efcaae6d32390376b1a5358019d65d99c79fe827"
    sha256 cellar: :any, arm64_tahoe:       "ad89de7153eb51a0b4f5535b9c0783019c58d00d0f1917262a9458a3c642a1e5"
    sha256 cellar: :any, arm64_sequoia:     "ef1194b6a73bce758e758bae7d6adadc17b1a4bb4e059945767086c4763475ab"
    sha256 cellar: :any, arm64_linux:       "260ab8bd651bd1708989b2be5773fe8dd96df587443d61b91412a4d1efb0c8fb"
    sha256 cellar: :any, x86_64_linux:      "e531bdff40a6ea5ac9e0bc92032463e508782303ea5336f773116dcea33daa46"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "gmp"
  depends_on "primesieve"

  uses_from_macos "m4" => :build

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install"
    system "./configure", "--enable-openmp", "--enable-shared", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    # Test the ecm binary: factor 121 = 11 * 11
    assert_match "Factor found", pipe_output("#{bin}/ecm 100", "121\n")

    # Test linking against libecm using the P-1 method, which is
    # deterministic: P-1 with B1=5 finds 31 from 3937 = 31 * 127
    # because 31-1 = 30 = 2*3*5 is 5-smooth while
    # 127-1 = 126 = 2*3^2*7 is not.
    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <gmp.h>
      #include <ecm.h>

      int main(void) {
        mpz_t n, f;
        ecm_params q;

        mpz_init_set_ui(n, 3937);
        mpz_init(f);
        ecm_init(q);

        q->method = ECM_PM1;

        int ret = ecm_factor(f, n, 5.0, q);
        if (ret <= 0 || mpz_cmp_ui(f, 31) != 0)
          return 1;

        ecm_clear(q);
        mpz_clear(f);
        mpz_clear(n);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-o", "test",
           "-I#{include}", "-L#{lib}", "-L#{formula_opt_lib("gmp")}",
           "-L#{formula_opt_lib("primesieve")}",
           "-lecm", "-lgmp", "-lprimesieve"
    system "./test"
  end
end
