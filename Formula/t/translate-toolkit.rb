class TranslateToolkit < Formula
  include Language::Python::Virtualenv

  desc "Toolkit for localization engineers"
  homepage "https://toolkit.translatehouse.org/"
  url "https://files.pythonhosted.org/packages/ef/34/f48bfcb89567add4e0edc7b3e4c1b58ef2b333d9944adc03936521263d2e/translate_toolkit-3.21.4.tar.gz"
  sha256 "3f97897348063fccc9cad9491f0bfcec54e4b7dd1f78a5e90ee69ffdc22cadc9"
  license "GPL-3.0-or-later"
  head "https://github.com/translate/translate.git", branch: "master"

  bottle do
    manifest_sha256 "c5f011abae9396020983b05850689da56ba5ed2128e10dd57629e0c546c3dfb7"
    sha256 cellar: :any, arm64_golden_gate: "10d8ba50667277cd0913526566c37f2a2b3adabc9deb0516e7b88a7ca5995891"
    sha256 cellar: :any, arm64_tahoe:       "0ad1314c1970169c1eb24927aacff95cc4cccbdba2ae0d8fe9c0f3bcf03392df"
    sha256 cellar: :any, arm64_sequoia:     "053bb16b6723eb2bc5774997b98399da3e2867ff8751a49dd8c61d0c390f24c6"
    sha256 cellar: :any, arm64_linux:       "a384f15317bf89086391543a5537c296535119af7341de5b6446f370523275d3"
    sha256 cellar: :any, x86_64_linux:      "c2af99d6ce68a61f09b1484c66cf60b46bd3678abf205da4216bc2ab38c63e4a"
  end

  depends_on "rust" => :build # for `unicode_segmentation_py`
  depends_on "python@3.15"

  uses_from_macos "libxml2", since: :ventura
  uses_from_macos "libxslt"

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "unicode-segmentation-rs" do
    url "https://files.pythonhosted.org/packages/76/ce/3ea1a212af193525f26dfe40f419d67b734c52b43dd5214839c214dbefbe/unicode_segmentation_rs-1.0.1.tar.gz"
    sha256 "9bd38cbd89338b5d16f8a029c37d4d5743e1c2c91602a1df860bb5661b8e8a0b"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    test_file = testpath/"test.po"
    touch test_file
    assert_match "Processing file : #{test_file}", shell_output("#{bin}/pocount --no-color #{test_file}")

    assert_match version.to_s, shell_output("#{bin}/pretranslate --version")
    assert_match version.to_s, shell_output("#{bin}/podebug --version")
  end
end
