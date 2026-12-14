class Trimmomatic < Formula
  desc "Flexible read trimming tool for Illumina NGS data"
  homepage "https://github.com/usadellab/Trimmomatic"
  url "https://github.com/usadellab/Trimmomatic/archive/refs/tags/v0.42.tar.gz"
  sha256 "f113a8768dc5cc7704996189d830c8c778b3a74deb58418e3125d7cff66f16ac"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/usadellab/Trimmomatic.git", branch: "main"

  bottle do
    manifest_sha256 "d8d11176394009a3cb787a28da4c71fe5d2c4c876887a5b110217751880e0513"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10069b436696e2841e9a8ece91c5fc09f92f59c4a4767d8f5b2e357bfab51041"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10069b436696e2841e9a8ece91c5fc09f92f59c4a4767d8f5b2e357bfab51041"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10069b436696e2841e9a8ece91c5fc09f92f59c4a4767d8f5b2e357bfab51041"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "94bb3ab6900a777ad0f7c922ef0634121fe443bce4a45205310465d4c38a9e27"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "94bb3ab6900a777ad0f7c922ef0634121fe443bce4a45205310465d4c38a9e27"
  end

  depends_on "maven" => :build
  depends_on "openjdk"

  deny_network_access!

  def fetch
    system "mvn", "dependency:go-offline"
  end

  def install
    system "mvn", "package", "-DskipTests"
    libexec.install "target/trimmomatic-#{version}.jar" => "trimmomatic.jar"
    libexec.install "adapters"
    bin.write_jar_script libexec/"trimmomatic.jar", "trimmomatic"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/trimmomatic -version")

    (testpath/"test.fq").write <<~EOS
      @U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
      +
      IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII0000000000
    EOS
    output = shell_output("#{bin}/trimmomatic SE -phred33 test.fq out.fq " \
                          "ILLUMINACLIP:#{libexec}/adapters/TruSeq3-SE.fa:2:30:10 " \
                          "LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:36 2>&1")
    assert_match "Completed successfully", output
    assert_path_exists testpath/"out.fq"
  end
end
