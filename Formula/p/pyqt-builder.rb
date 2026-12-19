class PyqtBuilder < Formula
  include Language::Python::Virtualenv

  desc "Tool to build PyQt"
  homepage "https://pyqt-builder.readthedocs.io/"
  url "https://files.pythonhosted.org/packages/41/8a/7422250da3d670b11063823f830a97cbce388a2f43b741c99d56e007df02/pyqt_builder-1.22.0.tar.gz"
  sha256 "7d1ca8bfa4f95460ff13f4e663efa78d35da3737aef67ba5fd051975d3fdb0f4"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/Python-PyQt/PyQt-builder.git", branch: "main"

  bottle do
    manifest_sha256 "77a3555d56328fb9ed3731403f45c6559411c7e8b9acdc8af201c4bf9723bb68"
    sha256 cellar: :any_skip_relocation, all: "461325a6001d952681f9d13941e20a45cecf4ea8a0c3621fb6b1c40909ce2a8e"
  end

  depends_on "python@3.15"

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "sip" do
    url "https://files.pythonhosted.org/packages/21/e7/8ed4c1c47bd8ebe7802578192e98f513308e9023fdc65c7d36a07aa80da2/sip-6.17.4.tar.gz"
    sha256 "a184c7d01adc6de0bccb50278b604e1ad45c22a6c0493f2b516d8e847e6732a9"
  end

  allow_network_access! :build

  def install
    venv = virtualenv_install_with_resources

    # Modify the path sip-install writes in scripts as we install into a
    # virtualenv but expect dependents to run with path to Python formula
    inreplace venv.site_packages/"sipbuild/builder.py", /\bsys\.executable\b/, "\"#{python3}\""
  end

  test do
    system bin/"pyqt-bundle", "-V"
    system libexec/"bin/python", "-c", "import pyqtbuild"
  end
end
