class Tox < Formula
  include Language::Python::Virtualenv

  desc "Generic Python virtualenv management and test command-line tool"
  homepage "https://tox.wiki/en/latest/"
  url "https://files.pythonhosted.org/packages/27/39/797c547b42401cb303f0ffbf15c7ee99ffe1d85b41c0e882b9c60a7d5135/tox-4.67.21.tar.gz"
  sha256 "4ba07e0fba341e3b16740fd227282bbb7098b856eafab6ee2d20140cff4d77c0"
  license "MIT"

  bottle do
    manifest_sha256 "a5b28675785dbe0b7349d828691b58215efbe15a36a2e45b5b48fb88438f26c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10ff090d0edc0b4230907a94071c7817abfcc9ffd1ac29c16bad6387db169b4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "10ff090d0edc0b4230907a94071c7817abfcc9ffd1ac29c16bad6387db169b4f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10ff090d0edc0b4230907a94071c7817abfcc9ffd1ac29c16bad6387db169b4f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4476c09bd1649eaab2b909305032f6a434cf83a8c1dc9ed444ff13d2aec510a2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4476c09bd1649eaab2b909305032f6a434cf83a8c1dc9ed444ff13d2aec510a2"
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
    url "https://files.pythonhosted.org/packages/40/b8/a74f3f881abc18a1c5a79db682eeaef2913703dc9c1b7abb39b880285f5b/filelock-4.3.3.tar.gz"
    sha256 "91d2427a74e2a5e78a1c94fc348dc8803b5f3f64dc5d6e6bab10bad29278650f"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "pyproject-api" do
    url "https://files.pythonhosted.org/packages/32/e4/a51838ca1b9c6135dc86eda7188e9681a023ecbf684c92e5df59f69deb2f/pyproject_api-1.12.6.tar.gz"
    sha256 "422f037b711cebc650241102a83496aeee6eba088597ce84b58b473760740ad7"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/ff/70/524200ff00d059fc41c264af018c275bbd7619ddf01698655acc50e989ee/python_discovery-1.9.10.tar.gz"
    sha256 "048422aae4cada8777488c9925f653e6831130016fa0809d6e07fa2c87df5dd1"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/9e/6c/e31a792707522130d4952a6a02c685514a31aee339bb88537badb39b021b/virtualenv-21.16.0.tar.gz"
    sha256 "7a8d8b57159e6db1079a22a0e18fde320ff542a007dabe14737eb9e3d3d232fc"
  end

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
