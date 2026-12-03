class Jello < Formula
  include Language::Python::Virtualenv

  desc "Filter JSON and JSON Lines data with Python syntax"
  homepage "https://github.com/kellyjonbrazil/jello"
  url "https://files.pythonhosted.org/packages/39/ca/0a9c66bae5e836a4d573dfdd2cdaf39c0fafa28bd3b959990830c53f0f8c/jello-2.0.0.tar.gz"
  sha256 "10d69379f67802bbbff7a83936a6c0cea74d94fe533a3822a1194fa9e8cc4a4e"
  license "MIT"

  bottle do
    manifest_sha256 "49355c4015b94dc78fa07c81a2159c55ad7046559abc4ccc9ed2b91738853e35"
    sha256 cellar: :any_skip_relocation, all: "0b7800376b1660b67e2a5500f3bdafe9914be55467f6f84450914f4299a79a9b"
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
