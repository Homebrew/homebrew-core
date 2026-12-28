class Chardet < Formula
  include Language::Python::Virtualenv

  desc "Python character encoding detector"
  homepage "https://chardet.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/56/25/a608572652722e09ece8dcc078b86ecb4a6d21d5b6e8cec99c76ff5c38cf/chardet-7.8.0.tar.gz"
  sha256 "6151f924ce02ecd5309740338e8b20968dfdc275ddaa2aa7fc8541ef2c208935"
  license "0BSD"

  bottle do
    manifest_sha256 "e2c002a0c1866bd94563fd436d23c0bec28171057121c5aa9e7953eaa6e3077c"
    sha256 cellar: :any_skip_relocation, all: "0590642f2994173cb765fc88b3da635d7a1af92015438cba6986cb8179f4f718"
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
