class TranslateToolkit < Formula
  include Language::Python::Virtualenv

  desc "Toolkit for localization engineers"
  homepage "https://toolkit.translatehouse.org/"
  url "https://files.pythonhosted.org/packages/b0/98/896f1931d2e8c04996f319024385633ffde2e0b7c72a10dfb1eb06a9ee2a/translate_toolkit-3.21.1.tar.gz"
  sha256 "71295f511d13ae00554c2594d5cffb329c3a32b108919d817e32231fe60a671d"
  license "GPL-3.0-or-later"
  head "https://github.com/translate/translate.git", branch: "master"

  bottle do
    manifest_sha256 "6c2e661d6c406b3099c4dd530aa23fcbb9786b4354d918cf79ea0ba9ec9da2e4"
    sha256 cellar: :any, arm64_golden_gate: "e1b79b0e563102f835f4e978aa670662a452e01748a87d308a402cf41c69c249"
    sha256 cellar: :any, arm64_tahoe:       "0a91e0212cb9900b2bc564176ebf3a9265302a80cc134fde85c5f550234e19e6"
    sha256 cellar: :any, arm64_sequoia:     "af28670fe7551ca1f90db02cc3e41cd9aac549ba3a6d61bd93638caa6134e0d3"
    sha256 cellar: :any, arm64_linux:       "ec1b87428e94082e14054c4a580463dfb62ab53029db1c9ea947080c9625cc2e"
    sha256 cellar: :any, x86_64_linux:      "603527fea61ee98e29a167cd9247b4b68e596b820d4dcb439d2dc0838d8c5b3b"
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
