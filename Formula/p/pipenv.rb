class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/48/30/b26ce5a15054f3e0b04313cb1e989fc1bc63ef093d19ac93e797311e7c6a/pipenv-2026.13.0.tar.gz"
  sha256 "690999e7e784404d9a6f0a4213588e81aaeac208c8d0e35d839a8cf060557f91"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "31d555d176cdd6283fb2d29636a12e08c7223250b5add60a10547f487b76bc40"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c4ca3b6733207771cff940b543ba8908b213091f45a579539db1054f25118cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9c4ca3b6733207771cff940b543ba8908b213091f45a579539db1054f25118cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c4ca3b6733207771cff940b543ba8908b213091f45a579539db1054f25118cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d331f82f0b400b135018e683e80b286de3eff85bb65c531cbef99008373056e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d331f82f0b400b135018e683e80b286de3eff85bb65c531cbef99008373056e0"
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
    url "https://files.pythonhosted.org/packages/95/a2/adc9a21c8f6de30a0851a76d169b1a46e0abf98decb4866fb23a8a742fd1/filelock-4.5.3.tar.gz"
    sha256 "d61a1ef06e7eb38e07eff592fc365bbb57e1811fc3f916cd571518a1f2743f60"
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
    url "https://files.pythonhosted.org/packages/6a/8a/53cb3824e3537c053b38f0c6d7d7b4d3c51ef12dce3302a7827de2592ab2/python_discovery-1.9.12.tar.gz"
    sha256 "93619c779007782b254b76b3c1015707534eea8fc06e0a4a2ca9140c80671b4e"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/5f/29/1a2afd47532a4cd4e86ca275ee25ef88e51450de129e8ab0844a3eff0a3a/virtualenv-21.17.5.tar.gz"
    sha256 "b72bad7321b6ef64c933d54c6249b6f1b33b5e69739a70426046f01dcc102622"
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
