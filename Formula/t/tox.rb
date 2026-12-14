class Tox < Formula
  include Language::Python::Virtualenv

  desc "Generic Python virtualenv management and test command-line tool"
  homepage "https://tox.wiki/en/latest/"
  url "https://files.pythonhosted.org/packages/35/06/081ce5b8ec533c73415e49ff1d2cea6c965b448aa40b2e971ad4474e65fa/tox-4.68.4.tar.gz"
  sha256 "4a93500ed1c70217ef6e77f32bbc692d81d3ae29fa9b14945ad99d4c4139f756"
  license "MIT"

  bottle do
    manifest_sha256 "c03951524938ca97f188584cf9af55816bdae4eb92e924b56c7c46228cc1d98f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17a11a428d9758855a79dc821f78ba650bf87bca3213c613ad874a79f02933af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "17a11a428d9758855a79dc821f78ba650bf87bca3213c613ad874a79f02933af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17a11a428d9758855a79dc821f78ba650bf87bca3213c613ad874a79f02933af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "03adff7b35286cc37d2641ee126197d51bd15082d614c8f39ac74319e7ec37c5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "03adff7b35286cc37d2641ee126197d51bd15082d614c8f39ac74319e7ec37c5"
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
    url "https://files.pythonhosted.org/packages/95/a2/adc9a21c8f6de30a0851a76d169b1a46e0abf98decb4866fb23a8a742fd1/filelock-4.5.3.tar.gz"
    sha256 "d61a1ef06e7eb38e07eff592fc365bbb57e1811fc3f916cd571518a1f2743f60"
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
    url "https://files.pythonhosted.org/packages/10/3b/a5020c28c6eb0c229c00e44eea6c7e6a355321252466047f5d64cbf6d65b/pyproject_api-1.14.0.tar.gz"
    sha256 "0e7e323dcb69cb06550bc67345deb4ff4fab7f044919cf57d116bd56e5bc2102"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/6a/8a/53cb3824e3537c053b38f0c6d7d7b4d3c51ef12dce3302a7827de2592ab2/python_discovery-1.9.12.tar.gz"
    sha256 "93619c779007782b254b76b3c1015707534eea8fc06e0a4a2ca9140c80671b4e"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/5f/29/1a2afd47532a4cd4e86ca275ee25ef88e51450de129e8ab0844a3eff0a3a/virtualenv-21.17.5.tar.gz"
    sha256 "b72bad7321b6ef64c933d54c6249b6f1b33b5e69739a70426046f01dcc102622"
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
