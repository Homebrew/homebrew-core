class PythonMarkdown < Formula
  include Language::Python::Virtualenv

  desc "Python implementation of Markdown"
  homepage "https://python-markdown.github.io"
  url "https://files.pythonhosted.org/packages/5e/95/13b149762bf89b86124cb1938b248dcc7419b6bd0fedc4383704d61fac75/markdown-3.11.5.tar.gz"
  sha256 "83f67474e06186dd2e60ff10c324dcdb90342479a83d9d16413b39ab3e4899d8"
  license "BSD-3-Clause"
  head "https://github.com/Python-Markdown/markdown.git", branch: "master"

  bottle do
    manifest_sha256 "b0698a943694da6b695296d197e0fc0507fe5015e316adbd5d578a0f128ec454"
    sha256 cellar: :any_skip_relocation, all: "0a3daf78b54ec07de8d4f2459f8a8d9a0ba7b2165ce1f51b8fd5f18263e2971f"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"test.md").write("# Hello World!")
    assert_equal "<h1>Hello World!</h1>", shell_output("#{bin}/markdown_py test.md").strip
  end
end
