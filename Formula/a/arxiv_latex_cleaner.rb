class ArxivLatexCleaner < Formula
  include Language::Python::Virtualenv

  desc "Clean LaTeX code to submit to arXiv"
  homepage "https://github.com/google-research/arxiv-latex-cleaner"
  url "https://files.pythonhosted.org/packages/ed/34/569d5ba61f0725bb9ac7e4155afe441223e906866da5609ea671070773b7/arxiv_latex_cleaner-1.4.4.tar.gz"
  sha256 "d345b3aca3aeec55c2df2a6a90b46970289aa331ffa541dedd421b7e91b457ee"
  license "Apache-2.0"
  head "https://github.com/google-research/arxiv-latex-cleaner.git", branch: "main"

  bottle do
    manifest_sha256 "cc41c631a593ef4cde126d5a616c55bcfb32868a4d3e4b3293faff845f799e29"
    sha256 cellar: :any, arm64_golden_gate: "48a15a515bdb35eb46a9d44316c68c9a29316e2d12ab66f701ab2d38a5a2062c"
    sha256 cellar: :any, arm64_tahoe:       "c0c36f9446fb2ae691652fd73ca764418f008ee5884fd3e31aa8fe6df5a0c5af"
    sha256 cellar: :any, arm64_sequoia:     "b05c424321f5bf0e11d122406a2bdd0eaf1094670d4267c1aefd6001dc915e69"
    sha256 cellar: :any, arm64_linux:       "f5a87e40ef72d7a126ed9d66178f4f621fb77aefc7bc8e351fcabf90758054b3"
    sha256 cellar: :any, x86_64_linux:      "eefc211a1714548e75ac28267f459248d18ec5368d40675992b3a2ba80420ad3"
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
    url "https://files.pythonhosted.org/packages/d0/26/2cd27250d7c1734919a02a3a4db7212e4ea3615ccf24109d9f5bc4258692/regex-2026.12.10.tar.gz"
    sha256 "85c33bab61df950b78b0084d72bd1ef636da68aaab453bd7a9852d3cbdb98c0f"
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
