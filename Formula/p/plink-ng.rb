class PlinkNg < Formula
  desc "Whole-genome association analysis toolset (PLINK 2.0)"
  homepage "https://www.cog-genomics.org/plink/2.0/"
  url "https://github.com/chrchang/plink-ng/archive/refs/tags/v2.0.0-b.1.6.tar.gz"
  version "2.0.0-b.1.6"
  sha256 "04e38fb1f0f8dbca7d69f828aad9dfcdd6dab5e4e2e675471744640ee9f10218"
  license all_of: ["GPL-3.0-or-later", "LGPL-3.0-or-later"]
  head "https://github.com/chrchang/plink-ng.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+-[ab]\.\d+(?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "bf42eb9076bae414f59c372b7929358c89ec382a388cc2d4e0344244cbd1f6db"
    sha256 cellar: :any, arm64_golden_gate: "a7c60ea5d3beff08e2e6019ef1a1d18e29456fb079fec33a9ac27826f4c4c8c4"
    sha256 cellar: :any, arm64_tahoe:       "8b229c5b70095b930d7ecc8e3a56a17b6d8c6c5433ec6f064e4fa1f9f2e5110e"
    sha256 cellar: :any, arm64_sequoia:     "0b2d7e426406e19798cd017bcc234dc6581a68083adc92d26883768050d92bb6"
    sha256 cellar: :any, arm64_linux:       "bf333eb65921ce1dc57afcffceaf0f249d2c8e8db4f16631336625d6a5217a5f"
    sha256 cellar: :any, x86_64_linux:      "51edf000c0752c2bc560d85c6dd99b4fb28376daf2f1b5e1ddb25c8cfcba27cd"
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
