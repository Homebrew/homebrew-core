class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/1b/2b/e71adcaa25662a60a636e09ecbddbd58fa980a3cf6a509ec2617b50166d2/virtualenv-21.17.4.tar.gz"
  sha256 "85c4373f108e9bca4e7e4f4e02de9fc1cf03aedfbc848c5b741a59914451c6a6"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "6b2d64df88b5c36464889c2ad9d8832492d47962d824d9695ca80b9d97ba2126"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6c248fc51fc0eb1ee4779a80e441f68cc5696fac5862669fb524fdb175b561d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6c248fc51fc0eb1ee4779a80e441f68cc5696fac5862669fb524fdb175b561d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6c248fc51fc0eb1ee4779a80e441f68cc5696fac5862669fb524fdb175b561d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8689a786b657ffd1cce7f0da93b560f1a65a3bac8e46232d8ae562248941103"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c8689a786b657ffd1cce7f0da93b560f1a65a3bac8e46232d8ae562248941103"
  end

  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/62/2b/b397e0df0d9245c76d36a1cf494542bf4740cdfef8ffa9740cf7021e296d/filelock-4.5.1.tar.gz"
    sha256 "12898bdcbcf55f9e8aaca891edb9d8005cec14e6526e5f8e76d35046e168d405"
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
