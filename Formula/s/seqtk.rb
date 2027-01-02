class Seqtk < Formula
  desc "Toolkit for processing sequences in FASTA/Q formats"
  homepage "https://github.com/lh3/seqtk"
  url "https://github.com/lh3/seqtk/archive/refs/tags/v1.7.tar.gz"
  sha256 "578f107d9aa2bbc57aa50ba1d623857efdd04edcf5fd6750f447ed8686367c8b"
  license "MIT"

  bottle do
    manifest_sha256 "d0599a6081c13eec89b30f4f6cd8ce19cd36a079aa740191774db95b13906de5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3aee0d4a974623511f2854c72b461e049235fe6c0b96c381b2717191edb97a85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82ac50b0db6a217ea916cded8cef51d8b6d3c840fb519a7668015787b5214cc4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8372402e380161ba634b9ce43712ea8ea978fea761baed98edf37b82fcbe66a"
    sha256 cellar: :any,                 arm64_linux:       "b4b37a7edefa29cbe056dad7ec9ce92bcdc0c96f28c3a848d0b337b72682866f"
    sha256 cellar: :any,                 x86_64_linux:      "6263bd6bd4e1d0f7f45dafb0cb13d7e18af11474d54d0cf600e04c2f374f085a"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "seqtk"
  end

  test do
    (testpath/"test.fasta").write <<~FASTA
      >U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCT
      CTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
    FASTA
    assert_match "TCTCTG", shell_output("#{bin}/seqtk seq test.fasta")
  end
end
