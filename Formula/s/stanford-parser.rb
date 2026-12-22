class StanfordParser < Formula
  desc "Statistical NLP parser"
  homepage "https://stanfordnlp.github.io/CoreNLP/tools_lex_parser.html"
  url "https://nlp.stanford.edu/software/stanford-parser-4.2.0.zip"
  mirror "https://distfiles.macports.org/stanford-parser/stanford-parser-4.2.0.zip"
  sha256 "8c2110c78f7f82b66bcf91089a18e415669eda4346bbd9a6e3bc2bde63e5fed1"
  license "GPL-2.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?stanford-parser[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "d4651b51010fcfb2e13d4ad731bf14fa317b18d103403429fe08eb1e3b2cc50f"
    sha256 cellar: :any_skip_relocation, all: "699a16febb7fd2e483deaa44dee2fafbbe29d00343efe37d31d01d3b0fa14fe1"
  end

  # Homepage and download are gone
  deprecate! date: "2026-12-16", because: :repo_removed, replacement_formula: "stanford-corenlp"
  disable! date: "2027-12-16", because: :repo_removed, replacement_formula: "stanford-corenlp"

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    bin.install Dir["#{libexec}/*.sh"]
    bin.env_script_all_files libexec, JAVA_HOME: formula_opt_prefix("openjdk")
  end

  test do
    system bin/"lexparser.sh", libexec/"data/english-onesent.txt"
  end
end
