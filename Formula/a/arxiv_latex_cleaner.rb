class ArxivLatexCleaner < Formula
  include Language::Python::Virtualenv

  desc "Clean LaTeX code to submit to arXiv"
  homepage "https://github.com/google-research/arxiv-latex-cleaner"
  url "https://files.pythonhosted.org/packages/d6/58/821d6ceb815eee35bbc45a4c46b28fc2154c03f599cb8cd7ca9cea7e53df/arxiv_latex_cleaner-1.4.2.tar.gz"
  sha256 "fca5712358cfc499bdc1baf381d661ab9f502103edb43882f7ec90b63b61665d"
  license "Apache-2.0"
  head "https://github.com/google-research/arxiv-latex-cleaner.git", branch: "main"

  bottle do
    manifest_sha256 "936d4c65961aa83e7d82b536ea076a45f539af5c19c7e52955d5dd3b59ff72bd"
    sha256 cellar: :any, arm64_golden_gate: "63f95742d3aae89832a7653b744bff68d3f36785eeead1e369c5fbd776bcac62"
    sha256 cellar: :any, arm64_tahoe:       "b7c684dd540a390c70366b38f754b21a1a0f4eb65b1def385906b557c64040cf"
    sha256 cellar: :any, arm64_sequoia:     "2e7fed4f3b2a96addca2dffd92613058c0bcca477d9bab8e82f1ad1a0aa4c7f0"
    sha256 cellar: :any, arm64_linux:       "b858a16b8e181587ac08c5275acd9fe207dedf4d7a36f6966626a83bc2526caf"
    sha256 cellar: :any, x86_64_linux:      "6b5b3c495a44e948de96e208889d48be2f42693536d9d57fde0dccad3f71b94d"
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
