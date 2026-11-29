class ArxivLatexCleaner < Formula
  include Language::Python::Virtualenv

  desc "Clean LaTeX code to submit to arXiv"
  homepage "https://github.com/google-research/arxiv-latex-cleaner"
  url "https://files.pythonhosted.org/packages/02/23/86755a9722b62e8f24fe090755e2b8b6454f304f1eff86126ecf257e9fbe/arxiv_latex_cleaner-1.4.0.tar.gz"
  sha256 "7c52ca979909ea0dbfa8b0ee7f8bb76cbb0c81a4b6c52e7b348b550b32e72be5"
  license "Apache-2.0"
  head "https://github.com/google-research/arxiv-latex-cleaner.git", branch: "main"

  bottle do
    manifest_sha256 "51e8ef640ed3dfe5bbc5326b36e452c168ceaa76d657c6ef1a84c8220b1cc69f"
    sha256 cellar: :any, arm64_golden_gate: "13c02d2e36c48715b81ced0a426c7558678663ba0426619d3cdafc45f2427f6f"
    sha256 cellar: :any, arm64_tahoe:       "cb0bdf0372f8cb3dd183af0a59900b19f23be8e7a75b05465708471d1d94ab0b"
    sha256 cellar: :any, arm64_sequoia:     "e02a09001c3e821751d68dc6e7ced07b53dad567485300a60db4dbde979eb895"
    sha256 cellar: :any, arm64_linux:       "040bacf9d1c2bd1861e4ec8625646f615ede4ebc590febc628ca69ec934cdf30"
    sha256 cellar: :any, x86_64_linux:      "a92826fa1d40ff3affd30b6d6e003735073156abfbfc7100816411e626287227"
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
