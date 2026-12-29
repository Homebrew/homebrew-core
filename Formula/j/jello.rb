class Jello < Formula
  include Language::Python::Virtualenv

  desc "Filter JSON and JSON Lines data with Python syntax"
  homepage "https://github.com/kellyjonbrazil/jello"
  url "https://files.pythonhosted.org/packages/db/e9/fd075c107913f27f9222e97f7ada16db860680050d02755c6b45a06a6cae/jello-2.2.0.tar.gz"
  sha256 "18cc1831d56304d283deb7332af54e40cbdb47649147d1b55d932f21d22dccbb"
  license "MIT"

  bottle do
    manifest_sha256 "f1b2fbd43bda5ab5858b0a106f611de4141fa9c39855efa4fe8006eac692ce19"
    sha256 cellar: :any_skip_relocation, all: "120bf1143c4cef7cf63409c6f9edc779e51bde195c763ddcfa869ea3bbd95b27"
  end

  depends_on "python@3.15"

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    man1.install "man/jello.1"
  end

  test do
    assert_equal "1\n", pipe_output("#{bin}/jello _.foo", "{\"foo\":1}")
  end
end
