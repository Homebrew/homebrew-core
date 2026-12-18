class Rustqc < Formula
  desc "Fast genomics quality control tools for sequencing data"
  homepage "https://seqeralabs.github.io/RustQC/"
  url "https://github.com/seqeralabs/rustqc/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "2a7000e419093a74293eeb85ee3c22d59a3c10099a1bc744c77f40fc761c460b"
  license "GPL-3.0-or-later"
  head "https://github.com/seqeralabs/rustqc.git", branch: "main"

  bottle do
    manifest_sha256 "a37b0089e4c0748c03c4d2bd1f5dd5a38d299791e903281a04314614b7d01fce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a5baa04c377a36d69d045ab1112c988c075012329333cff1b2f214a605fe006"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e038a0ba312c00701887babcfd88a0eef1fd872efc83107f3fb0999fbbd8675"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c804c05584a7f5154de082738eda23f06fe17e7137a59aee916323b7a8181f4c"
    sha256 cellar: :any,                 arm64_linux:       "4a08201313a8610b936a5d41727463300c278451a39b8a59c95a599fc9ebfe25"
    sha256 cellar: :any,                 x86_64_linux:      "e3227b9aa03f37663584620ed276496fff158ae555ea8e234a1dba2bb5466b89"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "xz" => :build
  uses_from_macos "bzip2"
  uses_from_macos "curl"

  on_linux do
    depends_on "fontconfig" # `dlopen`ed by `plotters` to render QC plots
    depends_on "freetype"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"reads.sam").write <<~SAM
      @HD\tVN:1.6\tSO:coordinate
      @SQ\tSN:chr1\tLN:2000
      r1\t0\tchr1\t100\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
      r2\t0\tchr1\t120\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
      r3\t1024\tchr1\t120\t60\t50M\t*\t0\t0\t#{"ACGT" * 12}AC\t#{"I" * 50}
    SAM
    (testpath/"genes.gtf").write <<~GTF
      chr1\ttest\texon\t50\t500\t.\t+\t.\tgene_id "g1"; transcript_id "t1";
    GTF

    system bin/"rustqc", "rna", "--gtf", "genes.gtf", "reads.sam", "-o", "qc"

    # All three reads overlap the single annotated gene.
    counts = (testpath/"qc/featurecounts/reads.featureCounts.tsv").read
    assert_match(/^g1\tchr1\t50\t500\t\+\t451\t3$/, counts)

    assert_match "3 + 0 in total", (testpath/"qc/samtools/reads.flagstat").read
  end
end
