class Vsearch < Formula
  desc "Versatile open-source tool for microbiome analysis"
  homepage "https://github.com/torognes/vsearch"
  url "https://github.com/torognes/vsearch/archive/refs/tags/v2.33.0.tar.gz"
  sha256 "1addcc708eb9b2af3f841af20675541bc5ed0f7a3ed3512688bbf8769690a3cf"
  license any_of: ["BSD-2-Clause", "GPL-3.0-or-later"]

  bottle do
    manifest_sha256 "2a188f7a339d215310f3227db000f158faf6842a81d5b5bd4aac3cef7c983189"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8f2a347f9822d44454079288f080be04bc49c439c63114e6d344500e3aa0d66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "62f0c8d14d1e19deed61871aad9bad3bd188839b0f6e4fb9e32a112c76c1d2bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56bca80ae10df2a6a793b01910d10c68229636fa0d3f071befcf2e1ded2a7856"
    sha256 cellar: :any,                 arm64_linux:       "10f39d67651c8af28df0286304a83c85bf07010bca18b6c64e69b148c7ba68a7"
    sha256 cellar: :any,                 x86_64_linux:      "6e860f97c7e84a6ee9f00e70814ef0b7567e5703a2bfaca6252fac4bed685113"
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
