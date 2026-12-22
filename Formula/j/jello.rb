class Jello < Formula
  include Language::Python::Virtualenv

  desc "Filter JSON and JSON Lines data with Python syntax"
  homepage "https://github.com/kellyjonbrazil/jello"
  url "https://files.pythonhosted.org/packages/be/2a/e4a7db1c795ec7e3f85de817c7dd2cacbaddc907101c7ef523a34510bea9/jello-2.1.0.tar.gz"
  sha256 "62913fa88a5a30029bf5ba518d0734b4fdb58549651e78cff39bb2152a8e010e"
  license "MIT"

  bottle do
    manifest_sha256 "f1b2fbd43bda5ab5858b0a106f611de4141fa9c39855efa4fe8006eac692ce19"
    sha256 cellar: :any_skip_relocation, all: "120bf1143c4cef7cf63409c6f9edc779e51bde195c763ddcfa869ea3bbd95b27"
  end

  depends_on "python@3.15"

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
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
