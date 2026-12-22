class Pylint < Formula
  include Language::Python::Virtualenv

  desc "It's not just a linter that annoys you!"
  homepage "https://pylint.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/a4/9c/9514cdeb4390fc6b7a681117a6bf31b8ea45b6fe5a44c99d5c46e72dc9ee/pylint-4.2.1.tar.gz"
  sha256 "a3ef6a6e0d8028dcc89ca7226e4e52dafd3d1c9fd713142be9e8aeaa1e54bd0f"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "2c67f94ca1dc0fe3e90a968f0e95f96da833de392d891f29941d556608b61769"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe4487e396538b9138cb0f49935239a7d2f4b6c9f22a52c46fda1967b056067e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe4487e396538b9138cb0f49935239a7d2f4b6c9f22a52c46fda1967b056067e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe4487e396538b9138cb0f49935239a7d2f4b6c9f22a52c46fda1967b056067e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "230c78e4e9c4f4c176717a6d67f6ab17e5a591b6be3186eb7edfbe84a3257291"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "230c78e4e9c4f4c176717a6d67f6ab17e5a591b6be3186eb7edfbe84a3257291"
  end

  depends_on "rust" => :build # for `isort`
  depends_on "python@3.15"

  resource "astroid" do
    url "https://files.pythonhosted.org/packages/29/c5/305d7512148b4d40b012a34edd6d448e27532bc2070d206ef0d1b503b574/astroid-4.4.2.tar.gz"
    sha256 "9766f4ee4294b678dc73455546fc9a6ee403d711629a7a324dd77d61fef12dbe"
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
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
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
