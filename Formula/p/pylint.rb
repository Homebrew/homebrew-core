class Pylint < Formula
  include Language::Python::Virtualenv

  desc "It's not just a linter that annoys you!"
  homepage "https://pylint.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/30/5e/5a1e8c476c1a5905cbd7bc19057e1e21bab8d24dc3e6379538ad77351728/pylint-4.2.0.tar.gz"
  sha256 "6549f5534b6236aaa0848657a049b1a87cf95613f2bc7927aeb8301f744307d2"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "fcaf6b0d75508be4464a52587c3c79362e756eb93a8d21693d6794c2d8ab4a58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52f508f3dc29fefbe84e2386d496218f328307cc5b43097a509179869f67e227"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52f508f3dc29fefbe84e2386d496218f328307cc5b43097a509179869f67e227"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52f508f3dc29fefbe84e2386d496218f328307cc5b43097a509179869f67e227"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "03ea32bbbe1c2bc37135342fb0d8f1e2fd7169d6d5cc187cbb4c27f61cdf3a02"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "03ea32bbbe1c2bc37135342fb0d8f1e2fd7169d6d5cc187cbb4c27f61cdf3a02"
  end

  depends_on "rust" => :build # for `isort`
  depends_on "python@3.15"

  resource "astroid" do
    url "https://files.pythonhosted.org/packages/81/eb/733b277584a6b87059e42b97891eb34a5c347589cddd010636231ac6a5a4/astroid-4.4.1.tar.gz"
    sha256 "952df3bf8027f232a88cbb723d76add49f3f1a6a6876052489154b835095c82b"
  end

  resource "dill" do
    url "https://files.pythonhosted.org/packages/81/e1/56027a71e31b02ddc53c7d65b01e68edf64dea2932122fe7746a516f75d5/dill-0.4.1.tar.gz"
    sha256 "423092df4182177d4d8ba8290c8a5b640c66ab35ec7da59ccfa00f6fa3eea5fa"
  end

  resource "isort" do
    url "https://files.pythonhosted.org/packages/da/cf/068066b8fdab91cd40bcd63e483137908710a3d25a4d3a01b538be45d9d6/isort-9.0.2.tar.gz"
    sha256 "d2298980ce44350f11d9d24c8150eaef1883431ec203dddbb4e9b5c3ceb54c70"
  end

  resource "mccabe" do
    url "https://files.pythonhosted.org/packages/e7/ff/0ffefdcac38932a54d2b5eed4e0ba8a408f215002cd178ad1df0f2806ff8/mccabe-0.7.0.tar.gz"
    sha256 "348e0240c33b60bbdf4e523192ef919f28cb2c3d7d5c7794f74009290f236325"
  end

  resource "mypy-extensions" do
    url "https://files.pythonhosted.org/packages/d0/6f/43edf3be2748d0e40974a5ee046a8bb4c9961a4bdd3e7d5c6dcbf32d1af6/mypy_extensions-1.2.0.tar.gz"
    sha256 "c6e275a07f1c2fc096b62940452d0eaa3f3af7de45d704787866240a7c6d5a51"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    inreplace libexec/"pyvenv.cfg", HOMEBREW_PREFIX, prefix
  end

  test do
    (testpath/"pylint_test.py").write <<~PYTHON
      print('Test file'
      )
    PYTHON
    system bin/"pylint", "--exit-zero", "pylint_test.py"
  end
end
