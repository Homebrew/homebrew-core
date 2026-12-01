class ArxivLatexCleaner < Formula
  include Language::Python::Virtualenv

  desc "Clean LaTeX code to submit to arXiv"
  homepage "https://github.com/google-research/arxiv-latex-cleaner"
  url "https://files.pythonhosted.org/packages/26/05/c76f29166e7c64ced4ecd0f878cc60802b28c84f3bf9449cf3e3e7255cc3/arxiv_latex_cleaner-1.4.3.tar.gz"
  sha256 "bebac02282ece41bd527d9ef4fcd6218c7fa98f6f003e4c0a70908d0813e53bb"
  license "Apache-2.0"
  head "https://github.com/google-research/arxiv-latex-cleaner.git", branch: "main"

  bottle do
    manifest_sha256 "8a3f4c68ff55a4e84ded36200ae22cd120f3e48e4bd41d8e9455e194bafb12b6"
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
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/fa/b8/61d96601b737305a04161da340499cbb3299029d4ea0f9c717bc35977c2b/regex-2026.11.25.tar.gz"
    sha256 "d3ea8d9698f13f3fd08c65f9bed0bb07bcfff80b61dfa14d86b8cc398f886588"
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
