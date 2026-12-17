class Annotsv < Formula
  desc "Annotation and ranking of structural variations"
  homepage "https://lbgi.fr/AnnotSV/"
  url "https://github.com/lgmgeo/AnnotSV/archive/refs/tags/v3.5.11.tar.gz"
  sha256 "1249461c65534afa9bdf4fe8a9afd8c7414844071c2aa6ebf98f30c6f7b73a29"
  license "GPL-3.0-or-later"
  head "https://github.com/lgmgeo/AnnotSV.git", branch: "master"

  bottle do
    manifest_sha256 "c0585172d869f451f5e1616789c69136cf60b9229c1e14081195025114b1ce01"
    sha256 cellar: :any_skip_relocation, all: "e7d5c087843f46ee41a1e8c754c25e1661060bda0d74c38646a1e0f9add658e1"
  end

  depends_on "bcftools"
  depends_on "bedtools"
  depends_on "tcl-tk"

  deny_network_access!

  def install
    # Skip `install-variantconvert` and `install-exomiser-resources`, which fetch from the network
    install_args = %w[
      install-configfile
      install-executable
      install-tcl-toolbox
      install-bash-toolbox
      install-doc
      install-others-doc
    ]

    ENV.deparallelize
    system "make", "PREFIX=#{libexec}", "TCL_VERSION=tcl", *install_args

    (bin/"AnnotSV").write_env_script libexec/"bin/AnnotSV",
                                     PATH: "#{formula_opt_bin("tcl-tk")}:#{formula_opt_bin("bedtools")}:" \
                                           "#{formula_opt_bin("bcftools")}:$PATH"
  end

  def caveats
    <<~EOS
      The annotation data sources are not bundled. Download them from
        https://github.com/lgmgeo/AnnotSV#readme
      and pass the directory with `AnnotSV -annotationsDir <path>`.
    EOS
  end

  test do
    annotations = testpath/"annotations"
    human = annotations/"Annotations_Human"
    genes = human/"Genes/GRCh38"
    genebased = human/"Gene-based/NCBIandHGNCgeneID"
    benign = human/"SVincludedInFt/BenignSV/GRCh38"
    pathogenic = human/"FtIncludedInSV/PathogenicSV/GRCh38"
    [genes, genebased, benign, pathogenic].each(&:mkpath)

    gene = "1\t150000\t160000\t+\tTESTGENE\tNM_000546\t151000\t159000\t150000,158000,\t152000,160000,\n"
    (genes/"genes.RefSeq.sorted.bed").write gene
    (genes/"genes.ENSEMBL.sorted.bed").write gene
    (genes/"transcript_version.RefSeq.tsv").write "NM_000546\t6\n"
    (genes/"transcript_version.ENSEMBL.tsv").write "NM_000546\t6\n"
    (genebased/"geneSymbol_NCBIandHGNCgeneID.tsv").write <<~TSV
      genes\tNCBI_gene_ID\tHGNC_gene_ID
      TESTGENE\t7157\tHGNC:11998
    TSV
    %w[Loss Gain Ins Inv].each do |svtype|
      (benign/"benign_#{svtype}_SV_GRCh38.sorted.bed").write "1\t140000\t170000\tbenign\t0.5\n"
      (pathogenic/"pathogenic_#{svtype}_SV_GRCh38.sorted.bed").write "1\t150500\t151500\tpathogenic\tTESTGENE\n"
    end

    (testpath/"input.bed").write "1\t100000\t200000\tDEL\n"
    system bin/"AnnotSV", "-SVinputFile", testpath/"input.bed",
                          "-annotationsDir", annotations,
                          "-outputDir", testpath, "-outputFile", "output.tsv"

    output = (testpath/"output.tsv").read
    assert_match "AnnotSV_ID\tSV_chrom\tSV_start\tSV_end", output
    assert_match "1_100001_200000__1\t1\t100001\t200000", output
    assert_match "TESTGENE", output
    assert_match "NM_000546", output
  end
end
