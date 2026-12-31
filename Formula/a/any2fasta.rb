class Any2fasta < Formula
  desc "Convert various sequence formats to FASTA"
  homepage "https://github.com/tseemann/any2fasta"
  url "https://github.com/tseemann/any2fasta/archive/refs/tags/v1.0.7.tar.gz"
  sha256 "13d96aa1a3096048d2bce5b10a95d7c14a67aac01490bfb49b9eaf1d7bc32901"
  license "GPL-3.0-only"
  compatibility_version 1

  bottle do
    manifest_sha256 "ae0cb847b84f7c283eac31d16950d7db0a60939c105be1dfc4026d7623abcd43"
    sha256 cellar: :any_skip_relocation, all: "e247df201ccba1a0a0e8fbba60a48d6fcf7af50d5505628d67c6e134efd07719"
  end

  uses_from_macos "perl"

  deny_network_access!

  def install
    bin.install "any2fasta"
  end

  test do
    # https://github.com/tseemann/any2fasta/blob/master/test/test.clw
    (testpath/"test.clw").write <<~CLW
      CLUSTAL W (1.81) multiple sequence alignment

      gene02          ATGCTAGAATATGCTCTGAG--ATATTCAATATATCGTGCTAGGATATGCTCTGAGATAT
      gene01          ATGCRAGGATATGCTCTGAGATATATTCTATATATCGTGCTAGGATATGCTCTGAGATAT
      gene03          ATGCT---ACATGCTCTGAGACATATTCTATATATCGTGCTAGG---TGCTCTGAGATAT
                      ****    * **********  ****** ***************   *************

      gene02          ANNCTAGATATCGGCTAGGATATGTTCTGAGATATATTCTTTTATATCG
      gene01          ATTCTATATATCGGCTAGGATATGCTCTGAGATATATTC-TATATATCG
      gene03          ATTCTATATATCGGCTAGGATATGCTCTGAGATATATTC-TATATATCG
                      *  *** ***************** ************** * *******
    CLW

    assert_match <<~FASTA, shell_output("#{bin}/any2fasta -q test.clw")
      >gene02
      ATGCTAGAATATGCTCTGAG--ATATTCAATATATCGTGCTAGGATATGCTCTGAGATAT
      ANNCTAGATATCGGCTAGGATATGTTCTGAGATATATTCTTTTATATCG
      >gene01
      ATGCRAGGATATGCTCTGAGATATATTCTATATATCGTGCTAGGATATGCTCTGAGATAT
      ATTCTATATATCGGCTAGGATATGCTCTGAGATATATTC-TATATATCG
      >gene03
      ATGCT---ACATGCTCTGAGACATATTCTATATATCGTGCTAGG---TGCTCTGAGATAT
      ATTCTATATATCGGCTAGGATATGCTCTGAGATATATTC-TATATATCG
    FASTA
  end
end
