class Fgbio < Formula
  desc "Tools for working with genomic and high throughput sequencing data"
  homepage "https://fulcrumgenomics.github.io/fgbio/"
  url "https://github.com/fulcrumgenomics/fgbio/releases/download/4.1.1/fgbio-4.1.1.jar"
  sha256 "cf569dd9f32dcdd4a38f2af7e2763eb16dcd1d5467e9414caeed027893b4ab36"
  license "MIT"

  bottle do
    manifest_sha256 "67893eb8beb662c35fea32033045bceb2ccc17e807b42cb07e99bdc667c05432"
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
