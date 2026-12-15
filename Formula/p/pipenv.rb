class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/b9/58/0706242e2bb68921224211adda7523dc64718ea429aec2f6ee3936f2d369/pipenv-2026.13.1.tar.gz"
  sha256 "77d20c5c6510b5ce8feaa66bf6a30b3322ffe9bbdba20c1f958d5003e3f2dafb"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "dc904da79bd977ff118bfe6d66e0d28629b591c8fef908bc40c6843acbe1d968"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9eb4bb3860a41adc712ffbfdd950bbf0e4b128816e937f948867521e8ca11af8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9eb4bb3860a41adc712ffbfdd950bbf0e4b128816e937f948867521e8ca11af8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9eb4bb3860a41adc712ffbfdd950bbf0e4b128816e937f948867521e8ca11af8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f62d9f72a83c6189950c1e343b0ad56378e14c41d0bac8be27b5f0cdfb4c853"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3f62d9f72a83c6189950c1e343b0ad56378e14c41d0bac8be27b5f0cdfb4c853"
  end

  depends_on "certifi" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "pipenv[completion]",
                exclude_packages: "certifi"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/5b/cb/cfe53c9a30fdd57bc0bf69b8b25cf3f7b136e871ea381282cf8a77c3da3d/argcomplete-3.9.1.tar.gz"
    sha256 "d69812b827ca8e5fb8fdac2c2732660f23bc5aa79ff2311379ae4d0c547abbe0"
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

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/5b/f4/42324c93fbc6974fdb9ed5c830f07a372677c057e4ff80a59d7c67146c06/python_discovery-1.9.13.tar.gz"
    sha256 "b98141b02a8a1b4b8a29b382fd917b67e751df34fffcb63f05da98e1b46004f4"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/d5/00/37ecaca63dad0ace0243ad9ff1ae4ca8ee3cf4ae4c23962c6c1dd2523393/virtualenv-21.18.0.tar.gz"
    sha256 "7ec29cfa141b0da1bf394a36a43b6ddecd9e479a60ea133881d4ffd8306968a4"
  end

  allow_network_access! [:build, :test]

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
