class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/fb/17/3ed7ba9a267a326191500ecd249cf908f2da011e418b423dcb7ec10de43c/djlint-1.55.2.tar.gz"
  sha256 "bfd3b8a6cd3e769106b58227ce9be28062a1e5fbce3ede6b494b987616def4a8"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "53a20bced726d0aa0b310b84b1f3b00098409d3b6988814db4ad9364870ba55c"
    sha256 cellar: :any, arm64_golden_gate: "4335f715e8fa5c7bd8913301e7af37ae90ed4f5b671a640674d582c1e2bcee97"
    sha256 cellar: :any, arm64_tahoe:       "9a44126e916e23c714db9a5920ae9aa27a922ef3108905c1389a0f5028bff562"
    sha256 cellar: :any, arm64_sequoia:     "d2921bc550764db32799e5601909a964451db121734407320ce787f5a96060d7"
    sha256 cellar: :any, arm64_linux:       "b417bc27c07b071223b4920da66dd18042861886c98703ca2974ce1054e908d6"
    sha256 cellar: :any, x86_64_linux:      "f1157de95d500acd65bb567caf11eb0cad84bff8ca3bb2e77b165ac53f4289cb"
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
    url "https://files.pythonhosted.org/packages/54/af/74d109006eee914656c52f2525a999d1b258376faafc469934b8b9ca05ca/json5-0.18.0.tar.gz"
    sha256 "56bce625b9ca9d43e11ca661161e0ef692103e8eb777dba1afb4779d951bad3c"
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
    url "https://files.pythonhosted.org/packages/8a/28/dc7ff121ba8bd1735a0f812d084a2dc39fcb58c4b1b5ddb485b7c5b52a8a/regex-2026.12.32.tar.gz"
    sha256 "cfbc5e9c225da35b048d3db929e2ab554489b734e481310fe60df1b56b91ab86"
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
