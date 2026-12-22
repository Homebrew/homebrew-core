class Plink1 < Formula
  desc "Whole-genome association analysis toolset"
  homepage "https://www.cog-genomics.org/plink/1.9/"
  url "https://github.com/chrchang/plink-ng/archive/refs/tags/v1.9.2.tar.gz"
  sha256 "5db678dc0ccb1f2e23e099a29b8420706a7d39f71cc9a2f9d3609fb6f410a943"
  license "GPL-3.0-or-later"
  head "https://github.com/chrchang/plink-ng.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(1(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4f91b8b729e7c82bc13f509e9845d2e8f54f9acad830eb574b33dedd80e59d0b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c739e2608d51c3a86f66578371d52a9ae5aa98b934be17199e55e11ade06aed1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5c26e26a68a2d814b9c8ae00329c99d1b2c8559b7231c2e1af5c8a49c1dadc82"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d23080d3cdb1bc86248717f9d118870f7eadb15c387e0aa5b561708d94bcf5e7"
    sha256 cellar: :any,                 arm64_linux:       "5a37a067ff7559864fbb1b5269223ee1e85835611cc190d555fa3617ce23ba59"
    sha256 cellar: :any,                 x86_64_linux:      "51ca85b2863b9a1bc30ed389471fdef604a84a2621bbbacc553240e39233058c"
  end

  on_linux do
    depends_on "openblas"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "putty", because: "both install a `plink` binary"

  deny_network_access!

  def install
    # PLINK 1.9 lives in the `1.9` subdirectory of the plink-ng repository.
    cd stable.version.major_minor.to_s do
      # Link against the system zlib rather than a vendored copy that is not
      # shipped in the release tarball.
      args = ["ZLIB=-lz"]
      # OpenBLAS ships LAPACK, so a single -lopenblas replaces the ATLAS default.
      args << "BLASFLAGS=-L#{formula_opt_lib("openblas")} -lopenblas" if OS.linux?

      system "make", *args
      bin.install "plink"
    end
  end

  test do
    # Simulate a small cohort, then check the generated genotype file is usable.
    system bin/"plink", "--dummy", "50", "100", "--out", "dummy"
    assert_path_exists testpath/"dummy.bed"

    system bin/"plink", "--bfile", "dummy", "--freq", "--out", "freq"
    freqs = (testpath/"freq.frq").read
    assert_match "MAF", freqs
    assert_equal 101, freqs.lines.count

    # --pca goes through the BLAS/LAPACK backend.
    system bin/"plink", "--bfile", "dummy", "--pca", "2", "--out", "pca"
    assert_equal 2, (testpath/"pca.eigenval").read.lines.count
  end
end
