class Tox < Formula
  include Language::Python::Virtualenv

  desc "Generic Python virtualenv management and test command-line tool"
  homepage "https://tox.wiki/en/latest/"
  url "https://files.pythonhosted.org/packages/30/df/1618ad3fbfdc3d0d63beb87318aee896be9952503777d2d0b6b833a744e4/tox-4.70.0.tar.gz"
  sha256 "d08a8a5d0f21687d9c31ebf94ad3b95e896e5102c94d10c660139c5c5bb42cf0"
  license "MIT"

  bottle do
    manifest_sha256 "f1bfe26f9f22305dc81ebb708321acc38f0c7c59ae2529dfc194963c89b7e4b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35ccefae75487a279bbf870b54c8dd9109b4f435822e2786b7282611b0f7e369"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35ccefae75487a279bbf870b54c8dd9109b4f435822e2786b7282611b0f7e369"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35ccefae75487a279bbf870b54c8dd9109b4f435822e2786b7282611b0f7e369"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d08656d3f49e9bd9c27c84b522034fa8adbb75ed85a928fa722ae69b427a189a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d08656d3f49e9bd9c27c84b522034fa8adbb75ed85a928fa722ae69b427a189a"
  end

  depends_on "rust" => :build # for filelock > python-sbom-backend > uv_build > maturin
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
    url "https://files.pythonhosted.org/packages/e1/5a/5bdcce1c2256e39a5d0c9e67f3bfaccdf86d951b418b2efc8736a2a700e0/filelock-4.6.2.tar.gz"
    sha256 "0b1f2853ba8e2497316a5c8df19f02c2d658d3c4374a24206a5c8a0b071f874a"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "pyproject-api" do
    url "https://files.pythonhosted.org/packages/f2/d8/0dd1483be29d70eea2563ef6971ad898fce9a803400ac0ce5bf6fd0f7357/pyproject_api-1.14.2.tar.gz"
    sha256 "ca518ea59b8640691cda7dbb5ece3f3006c784a468640fc1bfa8cb18c8d9f9b3"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/b3/c8/49f28623dd01ac964e3410155d73a4c08fc425aa8597343e23e003a76284/python_discovery-1.9.14.tar.gz"
    sha256 "fe8ef14fa0cf529ff55f3a97b3b7bb271b736195cc51446fb1ba293be46d0062"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/d8/fe/7ffc0db3b7c8b7e0dcfbfd5e4299022eaf6d49dcb826fd7fb3e614bce2ba/virtualenv-21.19.0.tar.gz"
    sha256 "123b198e16bd4700b02c01513d1c3c4e97fb0efb19cdb76c434bb1a3585e9d05"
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
