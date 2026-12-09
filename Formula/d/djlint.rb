class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/4a/58/5bf3608a8f2b61ebdf70b7ced584f46b6466667966f602b0d8fe0b4ccc06/djlint-1.54.6.tar.gz"
  sha256 "7ee64f96472a002c4a6fc9da4bb43a87aa797b0bc3e608b0d4067966fd1f59a2"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "be32ca314753524046b0686bb4ad0a926c2aedf2c94a3c678d3bc23194811d98"
    sha256 cellar: :any, arm64_golden_gate: "2914f46968b88ed16c989e90e85b546620247de022c73c7761180ab25e96f3f8"
    sha256 cellar: :any, arm64_tahoe:       "d2351fa09dc7379e87972756699912e7858b2416c34fe4d6ae6ca1302f5c28d9"
    sha256 cellar: :any, arm64_sequoia:     "f6de63c5143b7f7b7e06d39768e328fd45fb5f855013a787768a3343c2db98d1"
    sha256 cellar: :any, arm64_linux:       "3c197cf8767510f659e524537e06def4feb0fc34b9372ed32b441884943a72a8"
    sha256 cellar: :any, x86_64_linux:      "16adaf4777842c5fc8bf7a2fed80c746af382f11a8f575fb41e8181c9f95b8e1"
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
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/c6/ce/00ee9dca7b505c0a7a75f887f45d85869d1f38c136ee6ef40c1da2939235/regex-2026.12.6.tar.gz"
    sha256 "5844feca8f9f11013f4a518acfea6898a3407889fd66f830b7dc75e90456849c"
  end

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
