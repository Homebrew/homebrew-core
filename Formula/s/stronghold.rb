class Stronghold < Formula
  include Language::Python::Virtualenv

  desc "Securely configure your Mac from the terminal"
  homepage "https://github.com/alichtman/stronghold"
  url "https://files.pythonhosted.org/packages/45/f3/c814da88c5ab35ee2e6d17ad89be377caa4941961c329bb537fa862f5560/stronghold-2.0.tar.gz"
  sha256 "7b9e8c45464d27ebbeb42c75fa084e85c15e668de35e93025c64ee92b414a4cd"
  license "MIT"

  bottle do
    manifest_sha256 "6a06833177a2e3d9d7b83b69ee1efc29e3e7b2fe01894259ec6491de82765b9f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66bd20c71cab2afb044ea3cd6e753490809bb0fd272e0c1709b1141b289b34de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ce8c170d13c602fb557671e8a5bee521b2176d6876adfc9ac5719b5fd366684"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7db3019a7b04c28b9eb05677d5d90ad0b028df5b0c4f08e5f39fc86064db12f0"
  end

  depends_on "rust" => :build # for uv_build > maturin
  depends_on :macos
  depends_on "python@3.15"

  resource "blessed" do
    url "https://files.pythonhosted.org/packages/67/c8/43e18a71236797a7bb07d4838798afd9fff0877b9cd1da00d20eaaf83ad5/blessed-1.53.0.tar.gz"
    sha256 "5392712c4be84071f81cb730e2135dfb6b24404739525365a10ea7447cb09a2f"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "editor" do
    url "https://files.pythonhosted.org/packages/c3/10/d3ace6204a16ad24d9c5e330b6b09e020967d3dda3b5a6c34caa182be7b7/editor-2.0.1.tar.gz"
    sha256 "6ecdff42bf4a32ba250f42676dbcdd75ce5fa498ca8dd1e1918c63a2518538cf"
  end

  resource "inquirer" do
    url "https://files.pythonhosted.org/packages/c1/79/165579fdcd3c2439503732ae76394bf77f5542f3dd18135b60e808e4813c/inquirer-3.4.1.tar.gz"
    sha256 "60d169fddffe297e2f8ad54ab33698249ccfc3fc377dafb1e5cf01a0efb9cbe5"
  end

  resource "jinxed" do
    url "https://files.pythonhosted.org/packages/ab/e4/68bbb23ad46cfc0133fb5cf6281f5580a29bf956a95d65d1fdf40e290b9d/jinxed-2.1.1.tar.gz"
    sha256 "af7f67b8e5fe6055ae5ce4f24c9537f92cfa8ee5a29a683284cf558fb1d1eee8"
  end

  resource "readchar" do
    url "https://files.pythonhosted.org/packages/ed/49/a10341024c45bed95d13197ec9ef0f4e2fd10b5ca6e7f8d7684d18082398/readchar-4.2.2.tar.gz"
    sha256 "e3b270fe16fc90c50ac79107700330a133dd4c63d22939f5b03b4f24564d5dd8"
  end

  resource "runs" do
    url "https://files.pythonhosted.org/packages/f2/ae/095cb626504733e288a81f871f86b10530b787d77c50193c170daaca0df1/runs-1.3.0.tar.gz"
    sha256 "cca304b631dbefec598c7bfbcfb50d6feace6d3a968734b67fd42d3c728f5a05"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  resource "xmod" do
    url "https://files.pythonhosted.org/packages/7a/3b/5a0d2670bab661164e27a5c27c448ae6204458c97cb94ccf89d0c47715bc/xmod-1.10.0.tar.gz"
    sha256 "b40b2a54d56684b01eb9627892b0c179918e8ef0bd4d7f3bac7a3fdba11cd6e6"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stronghold -v")

    # The menu needs a terminal, so this exits at the opening question before any setting is changed
    output = pipe_output(bin/"stronghold", "n", 1)
    assert_match "I have read the above carefully and want to continue", output
  end
end
