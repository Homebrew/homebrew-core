class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/82/f6/2e4151de98547898cf48b7beac1222b9dab6eb3ca6d7e8c03acd833bc28a/pipenv-2026.14.0.tar.gz"
  sha256 "49b5f7db6c20234572540476d5878ea890d38f0083177471982ee79b93ff03d1"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "63def35f541ab46824c7b3c8de421344bb916c68cf3b27081cf74fbf920f8afb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5226913618c1493052e5698d53ce54c8fe5e1e5aa0242c7da91e2f85504752e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5226913618c1493052e5698d53ce54c8fe5e1e5aa0242c7da91e2f85504752e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5226913618c1493052e5698d53ce54c8fe5e1e5aa0242c7da91e2f85504752e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "da00fdfee0ac5ad9ebe6572b2fcaaf926c934a0316475a388e7263bd2f191a5d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "da00fdfee0ac5ad9ebe6572b2fcaaf926c934a0316475a388e7263bd2f191a5d"
  end

  depends_on "rust" => :build # for filelock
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
    url "https://files.pythonhosted.org/packages/33/44/5d37914469482422d81588e1fa7b887f4ce7766bff6cae20fa3c954f306e/filelock-4.6.1.tar.gz"
    sha256 "b72b07931ad7e6033dd8c056d539727a97ada691de0b78cdc4c6cdc917fcc5c0"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/a2/2d/ee27732f2e2f29a14cbeaebfb5ffd4cd35e1d4336116dfc868c66b8868e6/platformdirs-4.15.1.tar.gz"
    sha256 "37a065fca59e22cfaa8774a1782e1583323c7675f6c2561f69a015d6669f6251"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/b3/c8/49f28623dd01ac964e3410155d73a4c08fc425aa8597343e23e003a76284/python_discovery-1.9.14.tar.gz"
    sha256 "fe8ef14fa0cf529ff55f3a97b3b7bb271b736195cc51446fb1ba293be46d0062"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/e5/d8/4b6a9b18aba5411b42b6064cba5e8fd1c9be8ee8e16b46bb7d18ad2df621/virtualenv-21.18.1.tar.gz"
    sha256 "a7bd065c3ac0c1d22f541065acfe4eb9ca047adac454d2585e8db0a77d4ce116"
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
