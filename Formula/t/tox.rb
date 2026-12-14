class Tox < Formula
  include Language::Python::Virtualenv

  desc "Generic Python virtualenv management and test command-line tool"
  homepage "https://tox.wiki/en/latest/"
  url "https://files.pythonhosted.org/packages/84/6e/5f10a25275031443d68121e64c9713ae60ec4806b426e6c40b548522085c/tox-4.68.3.tar.gz"
  sha256 "b0fef7470a903aca0d09200676d05b326634ae2c00ee5f116499bfe195fc873c"
  license "MIT"

  bottle do
    manifest_sha256 "e7e32c874caca94e13ae585e5c4b898d67e69ea9bb909a205414d1674362af8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a7c9be1fd88776c378bf4475b5e2a0c30a857469ecebccca5193bdeb3d33f50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a7c9be1fd88776c378bf4475b5e2a0c30a857469ecebccca5193bdeb3d33f50"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a7c9be1fd88776c378bf4475b5e2a0c30a857469ecebccca5193bdeb3d33f50"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1c9db10c04f72583463849ff59f8973f4c39da6144445b9a123944bf3f894c2c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1c9db10c04f72583463849ff59f8973f4c39da6144445b9a123944bf3f894c2c"
  end

  depends_on "python@3.15"

  resource "cachetools" do
    url "https://files.pythonhosted.org/packages/70/8f/a366660659cbbb76e9667021694495a74d4078074320cd6d757aeaa79fa2/cachetools-8.0.5.tar.gz"
    sha256 "cc2dbc2ee6c37e275b479eb2d3600582ac084a2018c19d2365be32f039264300"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/68/bc/d36966de7304047a1001a7559fbf266c464bb5d8cc85464536ef8c9bcc32/distlib-0.4.4.tar.gz"
    sha256 "ca4175b4ac7f71223cc30ed7248c45d2b38c2439d8ee6e498ab67ed63cf3508d"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/7c/39/51b235d04c19e43a3ab4c5ea5176449aecdb42d67ecbc0ea6cd212b4941b/filelock-4.4.2.tar.gz"
    sha256 "e7b6e583ddc6ed5c6989122d4d01ce7b3f7a7fbcf1399397cb6a35b0bec849ce"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "pyproject-api" do
    url "https://files.pythonhosted.org/packages/34/ab/2e52f6c57a14efee1613aa946a5bad7b3be98a3c27b73d4e81bb14899509/pyproject_api-1.13.0.tar.gz"
    sha256 "8e6b10ef8cd3282528e72a43174b28058e5a2e518021590e8efd37c14880c5e4"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/a8/94/0c9e79ea588ede8f0dd314f0198c8053fbd517cd1c3dcbf88d0ffce863ee/python_discovery-1.9.11.tar.gz"
    sha256 "08c3b3f48ddd712f537bd7b85998529fadcc258102aaa859f2f9fcc8ee3d479e"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/f3/e6/d81ef0a04c9454a33aa5bed212a3703a0f6029468b3504ed9d85357e6eae/virtualenv-21.17.2.tar.gz"
    sha256 "705728cafe7709f4bf40c59fe5d59d30e7c8defc546ae04a331b8a5222979c6b"
  end

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "usage", shell_output("#{bin}/tox --help")
    system bin/"tox"
    pyver = Language::Python.major_minor_version(python3).to_s.delete(".")

    system bin/"tox", "quickstart", "src"
    (testpath/"src/test_trivial.py").write <<~PYTHON
      def test_trivial():
          assert True
    PYTHON
    chdir "src" do
      system bin/"tox", "run"
    end
    assert_path_exists testpath/"src/.tox/py#{pyver}"
  end
end
