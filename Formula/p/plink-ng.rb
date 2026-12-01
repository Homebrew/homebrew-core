class PlinkNg < Formula
  desc "Whole-genome association analysis toolset (PLINK 2.0)"
  homepage "https://www.cog-genomics.org/plink/2.0/"
  url "https://github.com/chrchang/plink-ng/archive/refs/tags/v2.0.0-b.1.5.tar.gz"
  version "2.0.0-b.1.5"
  sha256 "8443b4e41c6c7d7245884645ce202b0e18227a8e0b41c03e651bb7261c7550bc"
  license all_of: ["GPL-3.0-or-later", "LGPL-3.0-or-later"]
  head "https://github.com/chrchang/plink-ng.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-[ab]\.\d+(?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "910840414136b0420d391fa4c69c0945ad6eb1b936a8796a7824164ad700df30"
    sha256 cellar: :any, arm64_golden_gate: "3c2a657277ecd6314987c56660bc224136457666198380079a575e8164c7f52b"
    sha256 cellar: :any, arm64_tahoe:       "8b642d05f7ab3975a64df35f43db89f22fe867d519bb98f2f03ba1b007b00e35"
    sha256 cellar: :any, arm64_sequoia:     "6093001738b7e87f49d6154768b988a8471eba486f03fea04408b66611a5e561"
    sha256 cellar: :any, arm64_linux:       "bf734f1e57d10327b267091df235b80e669499106ba59091fce068ee1f074946"
    sha256 cellar: :any, x86_64_linux:      "d1cfec3e956dee63d3d57fcd7a4f2da5d262ab460bdb07e583e0958ef931acc5"
  end

  depends_on "zstd"

  on_linux do
    depends_on "openblas"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    cd "2.0/build_dynamic" do
      # Link against zstd rather than the bundled copy.
      args = ["STATIC_ZSTD="]
      # OpenBLAS ships LAPACK and LAPACKE, so a single -lopenblas is enough.
      args += ["BLASFLAGS=-L#{formula_opt_lib("openblas")}", "BLASLIBS=-lopenblas"] if OS.linux?

      system "make", *args
      bin.install "plink2", "pgen_compress"
    end
  end

  test do
    # Simulate a small cohort, then check the generated genotype file is usable.
    system bin/"plink2", "--dummy", "50", "100", "--out", "dummy"
    assert_path_exists testpath/"dummy.pgen"

    system bin/"plink2", "--pfile", "dummy", "--freq", "--out", "freq"
    freqs = (testpath/"freq.afreq").read
    assert_match "ALT_FREQS", freqs
    assert_equal 101, freqs.lines.count

    system bin/"plink2", "--pfile", "dummy", "--make-bed", "--out", "binary"
    assert_path_exists testpath/"binary.bed"

    # --pca goes through the BLAS/LAPACK backend; it needs rare variants filtered.
    system bin/"plink2", "--pfile", "dummy", "--maf", "0.05", "--pca", "2", "--out", "pca"
    assert_equal 2, (testpath/"pca.eigenval").read.lines.count
  end
end
