class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/9a/ef/d8cbb1edc7eab4ddc6551a96ca560e888c8d4d71ba57bfbe1a2cf6df03a0/pipenv-2026.14.2.tar.gz"
  sha256 "48967b558a57273751676aefccd60c2f4b2ffc1fc29986fe3485165583126659"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "e3cda626a56b0d993ae9df5996f488a650ea7509b801a6c8b7ab6ded26d18308"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "877a5df5de913cd21d123e3e2bb3293b12741459666155239d999eff911bd4bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "877a5df5de913cd21d123e3e2bb3293b12741459666155239d999eff911bd4bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "877a5df5de913cd21d123e3e2bb3293b12741459666155239d999eff911bd4bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6fb75a94b71ffe785d8e178877ae979931fb9d0e65bc2092427c2b927a08e03e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6fb75a94b71ffe785d8e178877ae979931fb9d0e65bc2092427c2b927a08e03e"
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
    url "https://files.pythonhosted.org/packages/fd/31/6a97257d2f6c287adae314ac5cdaf20fd89d700497daacbb16b9fa415b73/filelock-4.7.0.tar.gz"
    sha256 "e8bd243a446fc6d5b72beaf66ea9c8fe861b9c9282cd22866c41e9899182c076"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/bb/5b/1d6f44ff97f88e99aa3aded23f86bf39b31344f5264624075d9e460a780c/python_discovery-1.9.15.tar.gz"
    sha256 "8d15f34d9132be6d6c9aa3293f46a793341172c5f12aeefd591daa3adcc61d12"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/d8/fe/7ffc0db3b7c8b7e0dcfbfd5e4299022eaf6d49dcb826fd7fb3e614bce2ba/virtualenv-21.19.0.tar.gz"
    sha256 "123b198e16bd4700b02c01513d1c3c4e97fb0efb19cdb76c434bb1a3585e9d05"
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
