class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/49/15/eb518b7ff84301d26deec854fb79c79835862a55b36e1c254236ecb95874/virtualenv-21.17.1.tar.gz"
  sha256 "e8a04a0e78bd20b30d4c240c7b67fdb763f3d0bb84bb6cf845666d47784e7754"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "4d0f1ced16e77909bc5a59f0b494c4f9e83288128b9a41201b469e6ed81b17b4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "241c3ab36703c759d6ff9d1011b7efacbb24b88dc621c3b580d528a00dfbbd5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "241c3ab36703c759d6ff9d1011b7efacbb24b88dc621c3b580d528a00dfbbd5e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "241c3ab36703c759d6ff9d1011b7efacbb24b88dc621c3b580d528a00dfbbd5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2a6511fd1de5ca25d1328324c902c445661605ef0739563827faae58f592abe8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2a6511fd1de5ca25d1328324c902c445661605ef0739563827faae58f592abe8"
  end

  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/68/bc/d36966de7304047a1001a7559fbf266c464bb5d8cc85464536ef8c9bcc32/distlib-0.4.4.tar.gz"
    sha256 "ca4175b4ac7f71223cc30ed7248c45d2b38c2439d8ee6e498ab67ed63cf3508d"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/78/e9/5f5cb2638fb4c01226e0077354612cc4662bc41b89dbb4d7e9f9a2faa7b8/filelock-4.4.1.tar.gz"
    sha256 "d56f9fd017c8ca443c70e44615f6c7f02d7396d302520ea9f8af01ce646fc28b"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/a8/94/0c9e79ea588ede8f0dd314f0198c8053fbd517cd1c3dcbf88d0ffce863ee/python_discovery-1.9.11.tar.gz"
    sha256 "08c3b3f48ddd712f537bd7b85998529fadcc258102aaa859f2f9fcc8ee3d479e"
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
