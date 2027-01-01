class Seqtk < Formula
  desc "Toolkit for processing sequences in FASTA/Q formats"
  homepage "https://github.com/lh3/seqtk"
  url "https://github.com/lh3/seqtk/archive/refs/tags/v1.7.tar.gz"
  sha256 "578f107d9aa2bbc57aa50ba1d623857efdd04edcf5fd6750f447ed8686367c8b"
  license "MIT"

  bottle do
    manifest_sha256 "7279ef3848b2229cf2e6baed90ee4c4077c1274b99dc500a72f0c0eb6393e5e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d8e1dfd53710a82aa9326729c125b0da014d875db7f00d804b95b4d37d4fa14"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d9c364ea31761c3bfbcfa0eed513f83da99e73a371edb25b16b8dec46ad9b45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7f134374a41269bd192dccce435186393124fb41d2c3368f8075f8aa37a2f38"
    sha256 cellar: :any,                 arm64_linux:       "6a28f16d27210826f62c7377b5d040d7a7260acb85074fcf822b51ee0e643c15"
    sha256 cellar: :any,                 x86_64_linux:      "ff7d6e293ab1a0ac091f8ea9fdc08ae74cb71e189c85518bc0580666035e6884"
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
