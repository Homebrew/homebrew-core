class StanfordCorenlp < Formula
  desc "Java suite of core NLP tools"
  homepage "https://stanfordnlp.github.io/CoreNLP/"
  url "https://huggingface.co/stanfordnlp/CoreNLP/resolve/v4.6.1/stanford-corenlp-latest.zip"
  sha256 "413173b79ce183d57ab88c2cc1a80d7da38c6bb607ba67ee9145e63abb709b7d"
  license "GPL-2.0-or-later"

  livecheck do
    url :homepage
    regex(/href=.*?stanford-corenlp[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "ec45ec7bf35d77ff71ea696f4605fe15534a6c6d20e680de7d5843be8f4a091c"
    sha256 cellar: :any_skip_relocation, all: "6604d7ba54db3fb7f9827533ee76ba3283b3342cb56b4e2adf179203298f0838"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    bin.install Dir["#{libexec}/*.sh"]
    bin.env_script_all_files libexec, JAVA_HOME: formula_opt_prefix("openjdk")
  end

  test do
    (testpath/"test.txt").write("Stanford is a university, founded in 1891.")
    system bin/"corenlp.sh", "-annotators tokenize,ssplit,pos", "-file test.txt", "-outputFormat json"
    assert_path_exists (testpath/"test.txt.json")
  end
end
