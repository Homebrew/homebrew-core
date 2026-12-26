class Isl < Formula
  # NOTE: Always use tarball instead of git tag for stable version.
  #
  # Currently isl detects its version using source code directory name
  # and update isl_version() function accordingly.  All other names will
  # result in isl_version() function returning "UNKNOWN" and hence break
  # package detection.
  desc "Integer Set Library for the polyhedral model"
  homepage "https://libisl.sourceforge.io/"
  url "https://libisl.sourceforge.io/isl-0.28.1.tar.xz"
  sha256 "e8cd19c1647f98eeb331542b057507e6ed7159288ae0012781d7a481992a16ff"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?isl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6dd8f15cd2336237391f844cb8005138581f1fec54c83149183b810d6cb9c2f6"
    sha256 cellar: :any, arm64_golden_gate: "70fd853b184e13b5d0aba7906d7ec595ddc8edb5e01bde116f5045cd942d61ab"
    sha256 cellar: :any, arm64_tahoe:       "5f2d85384333cd98ecf676a428fea5288f3b421d2670e523209496cd3a8770d5"
    sha256 cellar: :any, arm64_sequoia:     "443e5d1e018e20c6a98ddeb6cc4146ced9b552f269f99352b8f5c598426a2d3a"
    sha256 cellar: :any, arm64_linux:       "153130856a74a93365054fa42954623a97914d48b8e848fa78cceb3658d9dcec"
    sha256 cellar: :any, x86_64_linux:      "06ae0a1b450a0411001e5a629a81bd551f32e2cb5c214e0584c0c86f1f17256d"
  end

  head do
    url "https://repo.or.cz/isl.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "gmp"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--disable-dependency-tracking",
                          "--disable-silent-rules",
                          "--prefix=#{prefix}",
                          "--with-gmp=system",
                          "--with-gmp-prefix=#{formula_opt_prefix("gmp")}"
    system "make"
    system "make", "install"
    (share/"gdb/auto-load").install Dir["#{lib}/*-gdb.py"]
  end

  test do
    (testpath/"test.c").write <<~C
      #include <isl/ctx.h>

      int main()
      {
        isl_ctx* ctx = isl_ctx_alloc();
        isl_ctx_free(ctx);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lisl", "-o", "test"
    system "./test"
  end
end
