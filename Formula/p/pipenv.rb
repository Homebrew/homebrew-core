class Pipenv < Formula
  include Language::Python::Virtualenv

  desc "Python dependency management tool"
  homepage "https://github.com/pypa/pipenv"
  url "https://files.pythonhosted.org/packages/92/1d/929e1e127ff50fc398483d18a936dfb6a615555dfe18a3c67fb591a76200/pipenv-2026.17.4.tar.gz"
  sha256 "21d068db6b34753f221bf6843ea6f332863fa0edc25f099ba1059db9e09eb40a"
  license "MIT"
  head "https://github.com/pypa/pipenv.git", branch: "main"

  bottle do
    manifest_sha256 "bf6fd51d8f776af14a120beb3b12036857a51308b61bf7b329b7619533dfdf0d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbee0f3b4be8d2b1a1c12e0f3c956e71bc5356293f773d73d0dfaafa175be7cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbee0f3b4be8d2b1a1c12e0f3c956e71bc5356293f773d73d0dfaafa175be7cb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbee0f3b4be8d2b1a1c12e0f3c956e71bc5356293f773d73d0dfaafa175be7cb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "104e72c8bea8c84836506d70ccebf215fcd24e92993306114ca6f879ec51bf82"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "104e72c8bea8c84836506d70ccebf215fcd24e92993306114ca6f879ec51bf82"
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
    url "https://files.pythonhosted.org/packages/f2/a7/fd55dee5ed8ba34c112bb3a166e75ff20a1176781bd32af3d412bd92e7d6/python_discovery-1.9.16.tar.gz"
    sha256 "e47994a5ee081f7e59bd697f239a786720db74728989c6c5c42ffa17d145712f"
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
