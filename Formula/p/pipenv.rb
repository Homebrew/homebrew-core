class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/ce/26/033fdb36c7cfae684b4c6dd0d0615fcd91ed6164fe1e56a1c9b75200c3f9/pipenv-2027.0.3.tar.gz"
  sha256 "ada45fff61627ca0c93f9b639c3728a6d97e6ee84c4fe8d6c30ab7be5e839fd5"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "344a85a00d298e62b941b83ebdb735140bfb63a063f06159182774c965e865c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a6098f021945fbb3cde59a0692c1b0eec4fc1a14bebed2921ca8316b10b8912"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a6098f021945fbb3cde59a0692c1b0eec4fc1a14bebed2921ca8316b10b8912"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a6098f021945fbb3cde59a0692c1b0eec4fc1a14bebed2921ca8316b10b8912"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "569509f0f62c37904f1255f8296ba1e4bf0eadbeff6aaa71a167466b4edfb495"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "569509f0f62c37904f1255f8296ba1e4bf0eadbeff6aaa71a167466b4edfb495"
  end

  depends_on "rust" => :build # for filelock
  depends_on "certifi" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "pipenv[completion]",
                exclude_packages: "certifi"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "boolean-py" do
    url "https://files.pythonhosted.org/packages/c4/cf/85379f13b76f3a69bca86b60237978af17d6aa0bc5998978c3b8cf05abb2/boolean_py-5.0.tar.gz"
    sha256 "60cbc4bad079753721d32649545505362c754e121570ada4658b852a3a318d95"
  end

  resource "cyclonedx-python-lib" do
    url "https://files.pythonhosted.org/packages/db/01/8f498378c712632b3f4d022c464412831ebf3485516f3cbf0e8e1cf08062/cyclonedx_python_lib-11.14.0.tar.gz"
    sha256 "c8b4bf9c27c560e501b2070bb3f2513b653d65351e8516ae88fe3788efda30b9"
  end

  resource "defusedxml" do
    url "https://files.pythonhosted.org/packages/0f/d5/c66da9b79e5bdb124974bfe172b4daf3c984ebd9c2a06e2b8a4dc7331c72/defusedxml-0.7.1.tar.gz"
    sha256 "1bb3032db185915b62d7c6209c5a8792be6a32ab2fedacc84e01b52c51aa3e69"
  end

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/fd/31/6a97257d2f6c287adae314ac5cdaf20fd89d700497daacbb16b9fa415b73/filelock-4.7.0.tar.gz"
    sha256 "e8bd243a446fc6d5b72beaf66ea9c8fe861b9c9282cd22866c41e9899182c076"
  end

  resource "license-expression" do
    url "https://files.pythonhosted.org/packages/40/71/d89bb0e71b1415453980fd32315f2a037aad9f7f70f695c7cec7035feb13/license_expression-30.4.4.tar.gz"
    sha256 "73448f0aacd8d0808895bdc4b2c8e01a8d67646e4188f887375398c761f340fd"
  end

  resource "packageurl-python" do
    url "https://files.pythonhosted.org/packages/f5/d6/3b5a4e3cfaef7a53869a26ceb034d1ff5e5c27c814ce77260a96d50ab7bb/packageurl_python-0.17.6.tar.gz"
    sha256 "1252ce3a102372ca6f86eb968e16f9014c4ba511c5c37d95a7f023e2ca6e5c25"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "py-serializable" do
    url "https://files.pythonhosted.org/packages/48/8c/cad9596066de835b304be48b0eefa30dae1834afae6e670805831cc05ea2/py_serializable-2.2.0.tar.gz"
    sha256 "8e4fa02e8de819c0488ccdb69c2d3109274adcf224c02357fd8729cb12727aab"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/f2/a7/fd55dee5ed8ba34c112bb3a166e75ff20a1176781bd32af3d412bd92e7d6/python_discovery-1.9.16.tar.gz"
    sha256 "e47994a5ee081f7e59bd697f239a786720db74728989c6c5c42ffa17d145712f"
  end

  resource "sortedcontainers" do
    url "https://files.pythonhosted.org/packages/e8/c4/ba2f8066cceb6f23394729afe52f3bf7adec04bf9ed2c820b39e19299111/sortedcontainers-2.4.0.tar.gz"
    sha256 "25caa5a06cc30b6b83d11423433f65d1f9d76c4c6a0c90e3379eaa43b9bfdb88"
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
    assert_path_exists testpath/"pyproject.toml"
    assert_path_exists testpath/"pylock.toml"
    assert_match "requests", (testpath/"pyproject.toml").read
    assert_match "boto3", (testpath/"pyproject.toml").read
  end
end
