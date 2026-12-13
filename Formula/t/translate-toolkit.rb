class TranslateToolkit < Formula
  include Language::Python::Virtualenv

  desc "Toolkit for localization engineers"
  homepage "https://toolkit.translatehouse.org/"
  url "https://files.pythonhosted.org/packages/53/52/c17af86784835c4380d2a9e18c868896618f8a6a3adfe55b09e4cbbd2e4e/translate_toolkit-3.21.3.tar.gz"
  sha256 "648196be5106da49fcf9fedae87476c11cb206cc3c55862f4d0485756843195e"
  license "GPL-3.0-or-later"
  head "https://github.com/translate/translate.git", branch: "master"

  bottle do
    manifest_sha256 "e8577eb7463829f78e48fa6ab84e07092e0ee7a0ec7dfc482db104eb5f047441"
    sha256 cellar: :any, arm64_golden_gate: "5c8fe0c6bf8f5724dd0ce0045eb165b45a53a9fbef2ce93fa5a3cfe095edd65f"
    sha256 cellar: :any, arm64_tahoe:       "65b6b99dafc303f81a0b7afd44c5dbe85e323c25c0e4e5705e6f693b65ab80d5"
    sha256 cellar: :any, arm64_sequoia:     "12f53f1535877ab21bb199e7d001a74f62a64b92a9e582c29ffbe8f62373b9ed"
    sha256 cellar: :any, arm64_linux:       "e6fcece376a0ac059e7c8ecbbf3fd55c25d3b855e5b206e7dc1c310eb4122dda"
    sha256 cellar: :any, x86_64_linux:      "71d76f63ab578a58e69bc48dac7a69178f23359646bc746e91077666812808ad"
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
