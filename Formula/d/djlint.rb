class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/d7/25/d4e17ffbff1d4da3f992ebf9ddeccf08dc7d7dd9592b02957397ecc17066/djlint-1.54.19.tar.gz"
  sha256 "aab0a48c5f5c7f54b21c7b509221c2040ef1a62de2d3a405bdc8c5dd316be0bb"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "8c927e7da6f47fdf2eb440daf0ad46b6609882c5485c17c0f6b622c39f5f2d51"
    sha256 cellar: :any, arm64_golden_gate: "16924c866fcc3d48dc04a71876edd8029e0b9c254c17602b35c387264d1378e7"
    sha256 cellar: :any, arm64_tahoe:       "b1c9dc6b29ab259015b454a13a92e5c99d2b3f2f2a060de4d5866db9998104be"
    sha256 cellar: :any, arm64_sequoia:     "d5bf91e878c46e613cc5e7d787e24d30c16763010ba68f89bed2f78f196984fa"
    sha256 cellar: :any, arm64_linux:       "4d5beaec51731a4fb3b9766c9fe2fb78659df7bf09eb735688224dcd6ed27587"
    sha256 cellar: :any, x86_64_linux:      "692a8e5560b49a12962ab6f1f35b4b97a53789f16b413a11dec2443d86cfba23"
  end

  depends_on "libyaml"
  depends_on "python@3.15"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "cssbeautifier" do
    url "https://files.pythonhosted.org/packages/8f/b2/ed2890f0862fea7b79bb5224e22b2393376fdcd8f4b4e24dbbf1e9256d23/cssbeautifier-2.0.3.tar.gz"
    sha256 "2c2fd129342561029de86b1744efa231c9fafe26023dbc988a1deb0ca0f5c845"
  end

  resource "editorconfig" do
    url "https://files.pythonhosted.org/packages/88/3a/a61d9a1f319a186b05d14df17daea42fcddea63c213bcd61a929fb3a6796/editorconfig-0.17.1.tar.gz"
    sha256 "23c08b00e8e08cc3adcddb825251c497478df1dada6aefeb01e626ad37303745"
  end

  resource "jsbeautifier" do
    url "https://files.pythonhosted.org/packages/2e/81/e0e11e305caa89831a0c8e555638d588c28b426d1105e734e113b00efd5d/jsbeautifier-2.0.3.tar.gz"
    sha256 "9579d4e9dbaa00383f3efdff4c98c8140bb85ba319398e8b97cdaba27abd6ba3"
  end

  resource "json5" do
    url "https://files.pythonhosted.org/packages/16/1f/58a4d7ee466f81bc3c7337036380fc6d49de3afb7855d74f8121b1e89b32/json5-0.17.3.tar.gz"
    sha256 "8d0278ad34ebaa9c3af76d9519274811830224a2d1cd5af156dbd067f461b8a4"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/45/5d/783e6da8ba6a5b944434423fd853e1eef4ab5bcd645dc8b14db6e2d45ec5/regex-2026.12.28.tar.gz"
    sha256 "41f106140bdecc9b7bda70c0cfd6ea45e3295ce283e45ca1e4b80788836841cf"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"djlint", shell_parameter_format: :click)
  end

  test do
    assert_includes shell_output("#{bin}/djlint --version"), version.to_s

    (testpath/"test.html").write <<~HTML
      {% load static %}<!DOCTYPE html>
    HTML

    output = shell_output("#{bin}/djlint --reformat --no-github-output #{testpath}/test.html", 1)
    assert_match "1 file was updated.", output
  end
end
