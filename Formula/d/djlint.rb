class Djlint < Formula
  include Language::Python::Virtualenv

  desc "Lint & Format HTML Templates"
  homepage "https://djlint.com"
  url "https://files.pythonhosted.org/packages/79/d4/60a44c9dad0e59b70f63aa9d392d07dbc39c188b71fd3abe7577c6a8882c/djlint-1.54.16.tar.gz"
  sha256 "d3ccedccd39caef21aed502bb07d1f61da74aebf2a9133b52e9eb28fe259bc85"
  license "GPL-3.0-or-later"
  head "https://github.com/djlint/djLint.git", branch: "master"

  bottle do
    manifest_sha256 "daac719801b65811cbf6cc84c4a27f5b7c903c561b93b5861104c17e2e2887bb"
    sha256 cellar: :any, arm64_golden_gate: "30f7c6baf1d1e3d3df818d71b0e6bce2bcd950c86864fe76f2d3fb666beb4c71"
    sha256 cellar: :any, arm64_tahoe:       "e23de18c80857d12278f6082eb1aa7995af51e432999d8911d78a086d71d057c"
    sha256 cellar: :any, arm64_sequoia:     "4170a33312ffb55311dfa2a4d663e98fa3db048e8808be0ae1bfbc54d0cd9353"
    sha256 cellar: :any, arm64_linux:       "27dff24914059cb4150d01b4d13ef844ae61fd071ab565d02cec1428a4c6fa59"
    sha256 cellar: :any, x86_64_linux:      "0a0fea623bcbc705f13cf845c78dea95ea06dbc9b3234d9ae102dd23234b6239"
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
    url "https://files.pythonhosted.org/packages/ea/c3/93184f4accc22cb9d081fc298483da4d2d8be22c546933b423d806fef0e5/regex-2026.12.25.tar.gz"
    sha256 "2a8f5a70259819ff8c10f2065eb28219e9ae30b2faffd85282203d331636bc4f"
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
