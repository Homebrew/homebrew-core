class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/81/a4/f403cb36a8f1301ff50a06419f4de09f9888766c45bd09f19f915803ce4a/djlint-1.55.0.tar.gz"
  sha256 "46b8c8ee6f7fd7d1c9afe747d02089401772f22b3797266642a87a15e10526de"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "581bc7f26f3ef82a69e248d686732181e80c5f5439ef30000977fca57d16fd88"
    sha256 cellar: :any, arm64_golden_gate: "375bcf8565330a2963f57b4a26e9481679809e0612016cc71f9c79b94bc8264c"
    sha256 cellar: :any, arm64_tahoe:       "4d1600c326569d175de81d525c1842c86090325f41e4a31920077bc50f45cbe0"
    sha256 cellar: :any, arm64_sequoia:     "00721cef4ea54d1bf51a963e8d9ea62b8e08b5d1dd7e3f32a1ab413f761a25a3"
    sha256 cellar: :any, arm64_linux:       "c977af5c8137107faa5bd596d1b67c107a71a306ebde89cf0aa5aa6a59239418"
    sha256 cellar: :any, x86_64_linux:      "2ed633b9b14a8ef362b7a952d14e176e306d3943dbb718ca5b5ed1bb9f9a66ea"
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
    url "https://files.pythonhosted.org/packages/be/04/1620d9acec2b464f5d717e317d08536d5066dc925f674cefeec1d537bc63/regex-2026.12.31.tar.gz"
    sha256 "b6ff5c559a38a51b30680c00c267e80c79ab358ab81efb012ed6f58d4ae6e8a4"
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
