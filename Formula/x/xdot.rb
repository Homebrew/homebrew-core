class Xdot < Formula
  include Language::Python::Virtualenv

  desc "Interactive viewer for graphs written in Graphviz's dot language"
  homepage "https://github.com/jrfonseca/xdot.py"
  url "https://files.pythonhosted.org/packages/4b/5e/a8b3c13f87ebd57ceca126453798cc6eeb5765ef724df8a784949c8b451a/xdot-1.7.tar.gz"
  sha256 "831773ed85962552e0b8946049856564c46ee5ca0f86e3e1529b11978b6051ac"
  license "LGPL-3.0-or-later"
  head "https://github.com/jrfonseca/xdot.py.git", branch: "main"

  no_autobump! because: "`update-python-resources` cannot determine dependencies"

  bottle do
    rebuild 1
    manifest_sha256 "b877f2af606683545f4a24fa259a7b99cac1bcf50f93c8021f9918d20994aa27"
    sha256 cellar: :any_skip_relocation, all: "61a0a9fdd769202ed1407d6164637076b075c2a143f487d87b87e983cc153a84"
  end

  depends_on "adwaita-icon-theme"
  depends_on "graphviz"
  depends_on "gtk+3"
  depends_on "numpy"
  depends_on "py3cairo"
  depends_on "pygobject3"
  depends_on "python@3.15"

  pypi_packages exclude_packages: ["numpy", "pygobject"],
                extra_packages:   "graphviz"

  resource "graphviz" do
    url "https://files.pythonhosted.org/packages/f8/b3/3ac91e9be6b761a4b30d66ff165e54439dcd48b83f4e20d644867215f6ca/graphviz-0.21.tar.gz"
    sha256 "20743e7183be82aaaa8ad6c93f8893c923bd6658a04c32ee115edb3c8a835f78"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    # The GTK viewer cannot start inside brew's macOS test sandbox, so exercise the headless dot parser
    (testpath/"test.dot").write "digraph G { a -> b }"
    system formula_opt_bin("graphviz")/"dot", "-Txdot", "-o", "test.xdot", "test.dot"
    (testpath/"test.py").write <<~PYTHON
      from xdot.dot.lexer import DotLexer
      from xdot.dot.parser import DotParser

      class EdgeParser(DotParser):
          def handle_edge(self, src_id, dst_id, attrs):
              print(src_id.decode(), dst_id.decode(), "_draw_" in attrs)

      with open("test.xdot", "rb") as f:
          EdgeParser(DotLexer(buf=f.read())).parse()
    PYTHON
    assert_equal "a b True", shell_output("#{libexec}/bin/python test.py").strip
  end
end
