class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/59/69/232cb3740a2e5221d79ae8652b71fa8270ae496b151e078d1dc977a0f498/djlint-1.55.8.tar.gz"
  sha256 "fbccc9347a8fcf1f2b86704d3175cdc55ffbb9ba7e5af39b7ba4148531435149"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "98cdde00155866d997bd7c61678ad29b924cc798d5e28780f9833303ea9f3716"
    sha256 cellar: :any, arm64_golden_gate: "3e913e81cccd4c68d1775f82c0007d1d776cb42784357a67b4c12657a7a6a52a"
    sha256 cellar: :any, arm64_tahoe:       "6f10af6833d02710234badf7351510ff7a12cf2ab5632dd60976269093d95bdc"
    sha256 cellar: :any, arm64_sequoia:     "500b69e6a807bd65edb693c32a6eabd2a84bd64e96d18dc70b4b36a4182e076d"
    sha256 cellar: :any, arm64_linux:       "c5c0ff013666254bd205a84bdc89039db5e83709ddd095f152cfb2b048cd27c0"
    sha256 cellar: :any, x86_64_linux:      "8d3f0a125e5ddd37d4d40b2c4bd5025c2eff762f040c12afb0062f9f154a9470"
  end

  depends_on "libyaml"
  depends_on "python@3.15"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "cssbeautifier" do
    url "https://files.pythonhosted.org/packages/43/12/d68b3ff67f52bcba2b55cc8ac681ffa4d092039f232cf74742b80d9140c0/cssbeautifier-2.1.0.tar.gz"
    sha256 "35c239c67c1f82d3ff82803198ae895a1480fc026ad15aa902f794f0e514488b"
  end

  resource "editorconfig" do
    url "https://files.pythonhosted.org/packages/88/3a/a61d9a1f319a186b05d14df17daea42fcddea63c213bcd61a929fb3a6796/editorconfig-0.17.1.tar.gz"
    sha256 "23c08b00e8e08cc3adcddb825251c497478df1dada6aefeb01e626ad37303745"
  end

  resource "jsbeautifier" do
    url "https://files.pythonhosted.org/packages/bd/77/324f444e23c672ac5fd3853cebebc81a4f3c279085c774b6d0ed37a4d835/jsbeautifier-2.1.0.tar.gz"
    sha256 "4efabe5c228f4c97f5ee6ca0a9c5699cc8bbf46e0858954621621ac43ac472ff"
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
