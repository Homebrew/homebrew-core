class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/f3/e6/d81ef0a04c9454a33aa5bed212a3703a0f6029468b3504ed9d85357e6eae/virtualenv-21.17.2.tar.gz"
  sha256 "705728cafe7709f4bf40c59fe5d59d30e7c8defc546ae04a331b8a5222979c6b"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "fd3c8b4c7b72f4fccc62f0db0c16d9838fbef5e6bc8716e37c7fdbfcddf8e233"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d398cb9ea7510f2494fd0af8a7214b88b73cd6961158e813de35ec8a298d577d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d398cb9ea7510f2494fd0af8a7214b88b73cd6961158e813de35ec8a298d577d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d398cb9ea7510f2494fd0af8a7214b88b73cd6961158e813de35ec8a298d577d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c181a618c7557df93a9ee1e7e4336700ab8b79b06875587bba4a6bc98e860b68"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c181a618c7557df93a9ee1e7e4336700ab8b79b06875587bba4a6bc98e860b68"
  end

  depends_on "python@3.15"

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
