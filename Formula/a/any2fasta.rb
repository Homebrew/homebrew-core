class Any2fasta < Formula
  desc "Convert various sequence formats to FASTA"
  homepage "https://github.com/tseemann/any2fasta"
  url "https://github.com/tseemann/any2fasta/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "e696f36e6c74ec55a3ef38ac7a7513c436f76548b62548b81145ef4722d1b725"
  license "GPL-3.0-only"
  compatibility_version 1

  bottle do
    manifest_sha256 "5e1aa5cfb9b6a22e7dc4163fa63ce3bc1f959a91715acf4e47696201ed234625"
    sha256 cellar: :any_skip_relocation, all: "bba7ed684a5d3c4472a5c4aa1bac8c7aadc293bf6e6e198a35ca094bfd867d28"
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
