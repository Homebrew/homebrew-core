class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/bb/1c/291199255b8558b9c2828d72dc0686d45b28c252966be7cf1566609c84d1/pipenv-2026.12.4.tar.gz"
  sha256 "0699d5c6c46cd453ee8882bff67b0929ebb388882ebbadd85004672bc66465f2"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "7dbdbcf9b6742d521e32342b0643719eb69e3687164f1022ff43b9296d1f3729"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f224d7768de7ab22faa981a2ceb6948a1892c527382acf06741d4010272624d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f224d7768de7ab22faa981a2ceb6948a1892c527382acf06741d4010272624d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f224d7768de7ab22faa981a2ceb6948a1892c527382acf06741d4010272624d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "348d5d0400a2d641e5630184b93a515ad26b1ec7b3ed8f05e3e48080ccbfb6b0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "348d5d0400a2d641e5630184b93a515ad26b1ec7b3ed8f05e3e48080ccbfb6b0"
  end

  depends_on "certifi" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "pipenv[completion]",
                exclude_packages: "certifi"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/19/0d/ca63f1b8b706c70590d0a4acc9c3c94ea8ed4dd9c83b4f7af195868abe76/argcomplete-3.8.0.tar.gz"
    sha256 "0114d634013e11ac92cc329b3a7d886c3506e98ddc7bb23c99b1782aacc8b8bd"
  end

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/68/bc/d36966de7304047a1001a7559fbf266c464bb5d8cc85464536ef8c9bcc32/distlib-0.4.4.tar.gz"
    sha256 "ca4175b4ac7f71223cc30ed7248c45d2b38c2439d8ee6e498ab67ed63cf3508d"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/b2/de/99f4266dc2b97503fe35af46d4bf54ea4d434bc322992103145c9de7da95/filelock-4.3.2.tar.gz"
    sha256 "4f0a21c70447782453c06bb20a9863ee385ead1abaef22049af79289496851b3"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/a7/8b/8ba2210506a25f82481d554833e475218d9d36e8bf1bb91649ba7d5ace32/python_discovery-1.9.9.tar.gz"
    sha256 "6dfa5a9d3bb478eaf4f4e6afe55dc8367ec4bcca61715c7f5542d3c5b2df51e8"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/20/e2/3f823c1394acf9e22d1f0e700d0edf3398209e99c04f69bcd50c279913ea/virtualenv-21.15.14.tar.gz"
    sha256 "6c6e7aaf88064767c75c32a9df92eaa425cee5db4cc21caf031a78d89375d57f"
  end

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(libexec/"bin/register-python-argcomplete", "pipenv", "--shell")
  end

  test do
    ENV["LC_ALL"] = "en_US.UTF-8"
    system bin/"pipenv", "--python", python3
    system bin/"pipenv", "install", "requests"
    system bin/"pipenv", "install", "boto3"
    assert_path_exists testpath/"Pipfile"
    assert_path_exists testpath/"Pipfile.lock"
    assert_match "requests", (testpath/"Pipfile").read
    assert_match "boto3", (testpath/"Pipfile").read
  end
end
