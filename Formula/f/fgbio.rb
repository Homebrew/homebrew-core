class Fgbio < Formula
  desc "Tools for working with genomic and high throughput sequencing data"
  homepage "https://fulcrumgenomics.github.io/fgbio/"
  url "https://github.com/fulcrumgenomics/fgbio/releases/download/4.1.1/fgbio-4.1.1.jar"
  sha256 "cf569dd9f32dcdd4a38f2af7e2763eb16dcd1d5467e9414caeed027893b4ab36"
  license "MIT"

  bottle do
    manifest_sha256 "d694cebe9672736d3e241ef727a179f2afcfb4a6fb9a5b22a0a4cb5fa8c9e6f5"
    sha256 cellar: :any_skip_relocation, all: "03ea7b7b280d63b143ab95aaeff84e80ba99915ff896017876b58d43047a56ff"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "fgbio-#{version}.jar"
    bin.write_jar_script libexec/"fgbio-#{version}.jar", "fgbio"
  end

  test do
    (testpath/"test.fasta").write <<~EOS
      >U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCT
      ctgtgtggattaaaaaaagagtgtctgatagcagc
    EOS
    assert_match "AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN",
                 shell_output("#{bin}/fgbio HardMaskFasta -i test.fasta -o /dev/stdout")
  end
end
