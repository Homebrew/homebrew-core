class Scs < Formula
  desc "Conic optimization via operator splitting"
  homepage "https://web.stanford.edu/~boyd/papers/scs.html"
  url "https://github.com/cvxgrp/scs/archive/refs/tags/3.4.0.tar.gz"
  sha256 "6c9cbb0188cc73011891f3cf9184771f574cdb0aa4d00fe9340d60859b7ef256"
  license "MIT"

  bottle do
    manifest_sha256 "b3d9abf1b9096f55b169b857b7a4e5667ef68bdaddbdd2f528da2522846400d3"
    sha256 cellar: :any, arm64_golden_gate: "01a9d8ca4cad1b939fe8e15ea6a09b00adc3fe3fdcdefd0874b0c44e1c44da36"
    sha256 cellar: :any, arm64_tahoe:       "e47b51be4cbd8c2b0359e5210d77bf7d4ba468ded8a5683071e22abd6e0a0867"
    sha256 cellar: :any, arm64_sequoia:     "db6b700dbc9615c31253caeb44c25a8543cd1ccdd02a6b6568c4cd14a9919ab0"
    sha256 cellar: :any, arm64_linux:       "334907d7c9b2cfc192417d03db919fa8658f2fbf72b376aa9ab7ec0d50a946a4"
    sha256 cellar: :any, x86_64_linux:      "1773221b49a65213f90f6370dc353c768151c9772aa31310c4422a2c8073458c"
  end

  on_linux do
    depends_on "openblas"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
    pkgshare.install "test/problems/random_prob"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <rw.h>
      #include <scs.h>
      #include <util.h>
      int main() {
        ScsData *d; ScsCone *k; ScsSettings *stgs;
        ScsSolution *sol = scs_calloc(1, sizeof(ScsSolution));
        ScsInfo info;
        scs_int result;

        _scs_read_data("#{pkgshare}/random_prob", &d, &k, &stgs);
        result = scs(d, k, stgs, sol, &info);

        _scs_free_data(d); _scs_free_data(k); _scs_free_sol(sol);
        return result - SCS_SOLVED;
      }
    C
    system ENV.cc, "test.c", "-I#{include}/scs", "-L#{lib}", "-lscsindir",
                   "-o", "testscsindir"
    system "./testscsindir"
    system ENV.cc, "test.c", "-I#{include}/scs", "-L#{lib}", "-lscsdir",
                   "-o", "testscsdir"
    system "./testscsdir"
  end
end
