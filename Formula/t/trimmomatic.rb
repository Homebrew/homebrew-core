class Trimmomatic < Formula
  desc "Flexible read trimming tool for Illumina NGS data"
  homepage "https://github.com/usadellab/Trimmomatic"
  url "https://github.com/usadellab/Trimmomatic/archive/refs/tags/v0.41.tar.gz"
  sha256 "ad4cd81f665a6b8b066fc9513cd4a13612fa98f06ada27988473248ee6110ad3"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/usadellab/Trimmomatic.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "4248f1a90af7ed8ab425532a42f350e3a4920c53276a1e20583db92fa9f27927"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8530f122c9b7b889fa38ebe80bef56c9400b2b557b95cfdffb5e88dd2f85bcc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8530f122c9b7b889fa38ebe80bef56c9400b2b557b95cfdffb5e88dd2f85bcc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8530f122c9b7b889fa38ebe80bef56c9400b2b557b95cfdffb5e88dd2f85bcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca9d296a07cb43aab7038aa9c110589ed5669fb544445cf1caea992207a173b5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ca9d296a07cb43aab7038aa9c110589ed5669fb544445cf1caea992207a173b5"
  end

  depends_on "maven" => :build
  depends_on "openjdk"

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
