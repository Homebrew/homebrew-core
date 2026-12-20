class ArxivLatexCleaner < Formula
  include Language::Python::Virtualenv

  desc "Clean LaTeX code to submit to arXiv"
  homepage "https://github.com/google-research/arxiv-latex-cleaner"
  url "https://files.pythonhosted.org/packages/33/86/185fe315ed2d0e9668c01fd792a3d7eb29252fc59c9c9b290035c2c84be7/arxiv_latex_cleaner-1.4.5.tar.gz"
  sha256 "9224c9cbde2c80c3b6b31f56712daae814dde15110c5c03f14609e3b10f671ae"
  license "Apache-2.0"
  head "https://github.com/google-research/arxiv-latex-cleaner.git", branch: "main"

  bottle do
    manifest_sha256 "708d7587cafcd1aee0cdc4c810deeb4c7e8b6193d7e093e719ce04dddc37f4b1"
    sha256 cellar: :any, arm64_golden_gate: "58a54d0ba75a956ff71078d15705f8bc34c3a046bb059f607edcca430cf6cea9"
    sha256 cellar: :any, arm64_tahoe:       "c1e60d92b763bbf4453a5a60fa96426ce0e8b2fd00c180ead097533117449cf3"
    sha256 cellar: :any, arm64_sequoia:     "e1a31b7e1e6d5f37bb6c580f35ba6d6f52bf4cc2cd545bb44a91bfd3a39fc03b"
    sha256 cellar: :any, arm64_linux:       "10d48eb6c7fc6ab53059fd6e6ea26574324cb122f39aba1fdafced45a9769911"
    sha256 cellar: :any, x86_64_linux:      "352c3c4e83def5951f54c4a8a43031992d35dc0c0eee30724cdb0ad0a7080fc3"
  end

  depends_on "libyaml"
  depends_on "pillow" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: "pillow"

  resource "absl-py" do
    url "https://files.pythonhosted.org/packages/1f/1d/58e2b5a6e4d703ccb2a029943d665974cb3d5a4fb2b3e3675dd03a9df10e/absl_py-2.5.1.tar.gz"
    sha256 "286e71c82c1a38e75bbcf185f9b37d0305ad7786535107cb49bf4df9ff2e1f95"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/d9/ba/c90ca0c8ab62bd547a9d200c2402c19147c2247f5deb4e21701474398be0/regex-2026.12.19.tar.gz"
    sha256 "a37cc60c211acc3964e62acea22188636f90c6d4a017e0b1adf171219f7ae724"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    latexdir = testpath/"latex"
    latexdir.mkpath
    (latexdir/"test.tex").write <<~TEX
      % remove
      keep
    TEX
    system bin/"arxiv_latex_cleaner", latexdir
    assert_path_exists testpath/"latex_arXiv"
    assert_equal "keep", (testpath/"latex_arXiv/test.tex").read.strip
  end
end
