class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/b9/e7/84c1fc418cfa1e6aa346aeb366dd1d6469cfe1d03b6b9d1b526701dbbcfa/linecast-2.16.0.tar.gz"
  sha256 "9c2e742fe0db4129f1d63c23054433ce78a56b0bd0f8648a398961366b8377fa"
  license "MIT"

  bottle do
    manifest_sha256 "38167ec77e5fb7bcc1fdb1ed7afd770dabff02f3a9517ec5f0f33b46b140eaa4"
    sha256 cellar: :any_skip_relocation, all: "8e5bd93dfcd4e0376df319750d5dce531b300b782d4d3632741dbf1d40b44cb7"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/linecast --version")

    output = shell_output("#{bin}/linecast sunshine --location 43.657,-70.258 --json")
    assert_match '"schema": 1', output
    assert_match '"sunrise":', output
    assert_match '"sunset":', output
  end
end
