class Jello < Formula
  include Language::Python::Virtualenv

  desc "Filter JSON and JSON Lines data with Python syntax"
  homepage "https://github.com/kellyjonbrazil/jello"
  url "https://files.pythonhosted.org/packages/39/ca/0a9c66bae5e836a4d573dfdd2cdaf39c0fafa28bd3b959990830c53f0f8c/jello-2.0.0.tar.gz"
  sha256 "10d69379f67802bbbff7a83936a6c0cea74d94fe533a3822a1194fa9e8cc4a4e"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "39af7044b90a97b2c65abe713d91090e0e3b048e15594f3e1601e85a0cd364cf"
    sha256 cellar: :any_skip_relocation, all: "c8309f9add296020c8fd450140fe405ecf2a8888b53b48c9e96d58ebed9f1a56"
  end

  depends_on "python@3.15"

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  def install
    virtualenv_install_with_resources
    man1.install "man/jello.1"
  end

  test do
    assert_equal "1\n", pipe_output("#{bin}/jello _.foo", "{\"foo\":1}")
  end
end
