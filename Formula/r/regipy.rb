class Regipy < Formula
  include Language::Python::Virtualenv

  desc "Offline registry hive parsing tool"
  homepage "https://github.com/mkorman90/regipy"
  url "https://files.pythonhosted.org/packages/e7/01/ad1e8434b0ea52d1b751d16c9c61186808d79748395ff7c1ee0e85fcf10d/regipy-6.6.0.tar.gz"
  sha256 "07e58c562820ba55996c7cba04e8c8214bd5bb453f62085d80fe1cf1e78785aa"
  license "MIT"
  head "https://github.com/mkorman90/regipy.git", branch: "master"

  bottle do
    manifest_sha256 "21b21dc3edcc91b573c64ed8170cdc876014ff8aae20274717294f59dc530014"
    sha256 cellar: :any_skip_relocation, all: "01eab4b317a04f7e1e7be1ec5a312072287e0399ea66409ae545180ee984b531"
  end

  depends_on "python@3.15"

  pypi_packages package_name: "regipy[cli]"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "construct" do
    url "https://files.pythonhosted.org/packages/02/77/8c84b98eca70d245a2a956452f21d57930d22ab88cbeed9290ca630cf03f/construct-2.10.70.tar.gz"
    sha256 "4d2472f9684731e58cc9c56c463be63baa1447d674e0d66aeb5627b22f512c29"
  end

  resource "inflection" do
    url "https://files.pythonhosted.org/packages/96/7c/85712730c674063d104d4577b75e748a72ba1aa5239ff730d30c26aca8f0/inflection-0.6.1.tar.gz"
    sha256 "8ae5f93bb0fc7c52afad1988f3730b3d8c56cde9dbc16effcd9b874310e3fdd3"
  end

  resource "pytz" do
    url "https://files.pythonhosted.org/packages/f5/b0/168030b0bfcc334cf09fa3313afdb888d892c8a0027324683d1de0ec277e/pytz-2026.6.tar.gz"
    sha256 "3b0fc2727707663d6e517936f444fd8a8b240f1fc32f4bf7ee03274245945284"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "homebrew-test_hive", :test do
    url "https://raw.githubusercontent.com/mkorman90/regipy/71acd6a65bdee11ff776dbd44870adad4632404c/regipy_tests/data/SYSTEM.xz"
    sha256 "b1582ab413f089e746da0528c2394f077d6f53dd4e68b877ffb2667bd027b0b0"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    cmds = %w[
      regipy-parse-header regipy-dump regipy-plugins-run
      regipy-plugins-list regipy-diff regipy-process-transaction-logs
    ]
    cmds.each do |cmd|
      generate_completions_from_executable(bin/cmd, shell_parameter_format: :click)
    end
  end

  test do
    testpath.install resource("homebrew-test_hive")

    system bin/"regipy-plugins-run", "-p", "computer_name", "-o", "out.json", "SYSTEM"
    h = JSON.parse(File.read("out.json"))
    assert_equal h["computer_name"][0]["name"], "WKS-WIN732BITA"
    assert_equal h["computer_name"][1]["name"], "WIN-V5T3CSP8U4H"
  end
end
