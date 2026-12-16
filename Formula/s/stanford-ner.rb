class StanfordNer < Formula
  desc "Stanford NLP Group's implementation of a Named Entity Recognizer"
  homepage "https://stanfordnlp.github.io/CoreNLP/tools_crf_ner.html"
  url "https://nlp.stanford.edu/software/stanford-ner-4.2.0.zip"
  mirror "https://distfiles.macports.org/stanford-ner/stanford-ner-4.2.0.zip"
  sha256 "06dd9f827106359bad90049c6952137502bc59ed40b9c88b448831b32cf55b2a"
  license "GPL-2.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?stanford-ner[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "2972a7b4ef6a7a2226b6a190332f69362487f37c80ec6b663ec25d38a1a3e32c"
    sha256 cellar: :any_skip_relocation, all: "caf1491537a74417f2d4070335d5c281ce60387d984726f77458b329b0fbe9c8"
  end

  # Homepage and source pages are gone
  deprecate! date: "2026-11-22", because: :repo_removed, replacement_formula: "stanford-corenlp"
  disable! date: "2027-11-22", because: :repo_removed, replacement_formula: "stanford-corenlp"

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    bin.install Dir["#{libexec}/*.sh"]
    bin.env_script_all_files libexec, JAVA_HOME: formula_opt_prefix("openjdk")
  end

  test do
    system bin/"ner.sh", libexec/"sample.txt"
  end
end
