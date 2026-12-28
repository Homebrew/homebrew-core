class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/b9/e7/84c1fc418cfa1e6aa346aeb366dd1d6469cfe1d03b6b9d1b526701dbbcfa/linecast-2.16.0.tar.gz"
  sha256 "9c2e742fe0db4129f1d63c23054433ce78a56b0bd0f8648a398961366b8377fa"
  license "MIT"

  bottle do
    manifest_sha256 "7622ea234d463a1cb48fe1b526005da73e65d7894bf6b7fb3ab3559f327cf35b"
    sha256 cellar: :any_skip_relocation, all: "2b02663b3c04e4fafd12d2713ec2c1b6d006fbb45ccd057088eed7f837f2d1f7"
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
