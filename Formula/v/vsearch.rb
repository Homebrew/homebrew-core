class Vsearch < Formula
  desc "Versatile open-source tool for microbiome analysis"
  homepage "https://github.com/torognes/vsearch"
  url "https://github.com/torognes/vsearch/archive/refs/tags/v2.33.0.tar.gz"
  sha256 "1addcc708eb9b2af3f841af20675541bc5ed0f7a3ed3512688bbf8769690a3cf"
  license any_of: ["BSD-2-Clause", "GPL-3.0-or-later"]

  bottle do
    rebuild 1
    manifest_sha256 "362ccbb273e7a841c812906be609f0b2d873fb9e5f9d1f7b5e715a7accaca661"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "19bc39c56f33c73f3cbbf16019c982ad0f558e646285409a897ab43e0ef986e4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eef0461819fb96453fd7b77282db24368b63cd20992063652bd4d14b72666f30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4cc7bb494d881bac7c62c253a3def38d566d13cf0194db8d64acf92a072881b"
    sha256 cellar: :any,                 arm64_linux:       "c9d4f32bb469884810765407375eebe0e6c6d0e9b98ffebb83799d27ff997d3a"
    sha256 cellar: :any,                 x86_64_linux:      "cbc92861fe7e2af77c72af71dda9aa92348cadf55b670a528615728fb175b483"
  end

  uses_from_macos "bzip2"
  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"test.fasta").write <<~FASTA
      >U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
    FASTA
    system bin/"vsearch", "--rereplicate", "test.fasta", "--output", "output.txt"
    assert_path_exists testpath/"output.txt"

    system "gzip", "-k", "test.fasta"
    system bin/"vsearch", "--fastx_uniques", "test.fasta.gz", "--fastaout", "uniques.fasta"
    assert_match "AGCTTTTCATTCTGACTGCAACGG", (testpath/"uniques.fasta").read

    system "bzip2", "-k", "test.fasta"
    system bin/"vsearch", "--fastx_uniques", "test.fasta.bz2", "--fastaout", "uniques_bz2.fasta"
    assert_match "AGCTTTTCATTCTGACTGCAACGG", (testpath/"uniques_bz2.fasta").read
  end
end
