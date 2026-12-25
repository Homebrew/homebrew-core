class Chardet < Formula
  include Language::Python::Virtualenv

  desc "Python character encoding detector"
  homepage "https://chardet.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/56/25/a608572652722e09ece8dcc078b86ecb4a6d21d5b6e8cec99c76ff5c38cf/chardet-7.8.0.tar.gz"
  sha256 "6151f924ce02ecd5309740338e8b20968dfdc275ddaa2aa7fc8541ef2c208935"
  license "0BSD"

  bottle do
    manifest_sha256 "187e93a4278610685779c47ddd7c1600e5f032fed0f96b89d11cac8fb0848293"
    sha256 cellar: :any_skip_relocation, all: "162251ba996471dce3d6ac4b59ea452f13e29e2501039d0a56a2a7770dfed7fd"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"test.txt").write "你好"
    output = shell_output("#{bin}/chardetect #{testpath}/test.txt")
    assert_match "test.txt: utf-8 with confidence", output
  end
end
