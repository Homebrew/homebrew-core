class TranslateToolkit < Formula
  include Language::Python::Virtualenv

  desc "Toolkit for localization engineers"
  homepage "https://toolkit.translatehouse.org/"
  url "https://files.pythonhosted.org/packages/fb/5d/c22c2dda81552539b7fb1a5e66e081b0d9cc9478d2321fb7879c9e695fad/translate_toolkit-3.21.2.tar.gz"
  sha256 "4f6f4cd3caac40559fd1d4dc22d71ce52e27e03bcf5094d77947a8c8e4109d30"
  license "GPL-3.0-or-later"
  head "https://github.com/translate/translate.git", branch: "master"

  bottle do
    manifest_sha256 "e71c161f213c92154e47aed2dfc916b3a2d063aa957293d0a0ae3e31108aa219"
    sha256 cellar: :any, arm64_golden_gate: "82dcc8d36d13ba1c013a429225f6cc65bb95d93244e9795f0e4f035386ecb234"
    sha256 cellar: :any, arm64_tahoe:       "94c3c3d22c878e2690d8ef97fac71468496c56e5a820c5433c36bc84d9f927e8"
    sha256 cellar: :any, arm64_sequoia:     "480917494007d17b900619b58bb1668e43e83e2d8661c797f49790d59b756ea1"
    sha256 cellar: :any, arm64_linux:       "aec179b761a3b69d6014df2a31116ca87782afcbf470a2201bf935437ec677de"
    sha256 cellar: :any, x86_64_linux:      "a45a82123239e12a6f86596fa1bce4532e905e9abfbe4de5337abb5a868a433e"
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
