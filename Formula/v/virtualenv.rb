class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/e5/d8/4b6a9b18aba5411b42b6064cba5e8fd1c9be8ee8e16b46bb7d18ad2df621/virtualenv-21.18.1.tar.gz"
  sha256 "a7bd065c3ac0c1d22f541065acfe4eb9ca047adac454d2585e8db0a77d4ce116"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "50f06cf30158d15d9914a6742045431ee0db081f8c2afd52c4fc3dd886c05989"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ebbb09f1c6dd73ef3a36a09f1b59457a8b7d6f8237f5ae5b506db9cdacff7158"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ebbb09f1c6dd73ef3a36a09f1b59457a8b7d6f8237f5ae5b506db9cdacff7158"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ebbb09f1c6dd73ef3a36a09f1b59457a8b7d6f8237f5ae5b506db9cdacff7158"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20d00305c62a885f612d36620f9f29fa4268c3402a2d5a3a979e055211b1c3c7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "20d00305c62a885f612d36620f9f29fa4268c3402a2d5a3a979e055211b1c3c7"
  end

  depends_on "rust" => :build # for filelock > python-sbom-backend > uv_build > maturin
  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/33/44/5d37914469482422d81588e1fa7b887f4ce7766bff6cae20fa3c954f306e/filelock-4.6.1.tar.gz"
    sha256 "b72b07931ad7e6033dd8c056d539727a97ada691de0b78cdc4c6cdc917fcc5c0"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/a2/2d/ee27732f2e2f29a14cbeaebfb5ffd4cd35e1d4336116dfc868c66b8868e6/platformdirs-4.15.1.tar.gz"
    sha256 "37a065fca59e22cfaa8774a1782e1583323c7675f6c2561f69a015d6669f6251"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/b3/c8/49f28623dd01ac964e3410155d73a4c08fc425aa8597343e23e003a76284/python_discovery-1.9.14.tar.gz"
    sha256 "fe8ef14fa0cf529ff55f3a97b3b7bb271b736195cc51446fb1ba293be46d0062"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    system bin/"virtualenv", "venv_dir"
    assert_match "venv_dir", shell_output("venv_dir/bin/python -c 'import sys; print(sys.prefix)'")
  end
end
