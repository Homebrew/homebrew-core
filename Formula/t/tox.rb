class Tox < Formula
  include Language::Python::Virtualenv

  desc "Generic Python virtualenv management and test command-line tool"
  homepage "https://tox.wiki/en/latest/"
  url "https://files.pythonhosted.org/packages/6b/7b/cd249b3017e52c03ac38b146ff1e88144e3f829bf0e69322d38947921b06/tox-4.69.0.tar.gz"
  sha256 "b06f2f14fc662310a5c4c88fc853393bad3e4189b0cc870f299c81ea08756558"
  license "MIT"

  bottle do
    manifest_sha256 "d892a5f5b088c929f97275cab40da6ac85b1950be450e1aac7dfb1a0f9f1cbbf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d990722d80a54b9009efce066f9fb800ccf018ac216557265085e83adec23792"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d990722d80a54b9009efce066f9fb800ccf018ac216557265085e83adec23792"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d990722d80a54b9009efce066f9fb800ccf018ac216557265085e83adec23792"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5cff1cc91f6ff746b25bef00105bbe863cde12a247282fbeabee34fec01e1a2c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5cff1cc91f6ff746b25bef00105bbe863cde12a247282fbeabee34fec01e1a2c"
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
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/12/dd/24042b44033a30ca2a7f5cf64ae40fd33b3469508dcc60844805a6c40467/filelock-4.6.0.tar.gz"
    sha256 "2551a23c23cc31420d022ffcbba97c6fc6999a1abb40a2ddeda38a72b91028c5"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/f3/8e/b120869a9fe1c7c171c924d51c0694b81d545c0eff4167d28729454956c7/platformdirs-4.15.0.tar.gz"
    sha256 "9eec30ef2018b9ce6c5644a64c9d87b3dbc2329dd759747bc61e5683238971c4"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "pyproject-api" do
    url "https://files.pythonhosted.org/packages/10/3b/a5020c28c6eb0c229c00e44eea6c7e6a355321252466047f5d64cbf6d65b/pyproject_api-1.14.0.tar.gz"
    sha256 "0e7e323dcb69cb06550bc67345deb4ff4fab7f044919cf57d116bd56e5bc2102"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/5b/f4/42324c93fbc6974fdb9ed5c830f07a372677c057e4ff80a59d7c67146c06/python_discovery-1.9.13.tar.gz"
    sha256 "b98141b02a8a1b4b8a29b382fd917b67e751df34fffcb63f05da98e1b46004f4"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/d5/00/37ecaca63dad0ace0243ad9ff1ae4ca8ee3cf4ae4c23962c6c1dd2523393/virtualenv-21.18.0.tar.gz"
    sha256 "7ec29cfa141b0da1bf394a36a43b6ddecd9e479a60ea133881d4ffd8306968a4"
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
