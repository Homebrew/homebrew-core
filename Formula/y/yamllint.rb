class Yamllint < Formula
  include Language::Python::Virtualenv

  desc "Linter for YAML files"
  homepage "https://github.com/adrienverge/yamllint"
  url "https://files.pythonhosted.org/packages/28/a0/8fc2d68e132cf918f18273fdc8a1b8432b60d75ac12fdae4b0ef5c9d2e8d/yamllint-1.38.0.tar.gz"
  sha256 "09e5f29531daab93366bb061e76019d5e91691ef0a40328f04c927387d1d364d"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/adrienverge/yamllint.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "2e54c012464da2b0404152dc24a588bfee92aa5ed2453e79d398310ed4fb78b4"
    sha256 cellar: :any, arm64_golden_gate: "23e5a8325433fa21c33748eb4c5cbf4515b62de8d2847654b567c369d6f25e99"
    sha256 cellar: :any, arm64_tahoe:       "0db8c28663f14fa2f1a36ae657e16926f43b0423f2979779c2bec1b2236f1920"
    sha256 cellar: :any, arm64_sequoia:     "a9cada2afc78d204fbd9cc7d25701b293652fb0396fbd6cdca2725e7505289b9"
    sha256 cellar: :any, arm64_linux:       "6349677a638aa84a0340d8b8118715da957eb9ba97436dff8aadc057031503c0"
    sha256 cellar: :any, x86_64_linux:      "23e4d8e8c92539cacdcbf689459bee3f119cd72784e2d977387a6839670ec784"
  end

  depends_on "sphinx-doc" => :build
  depends_on "libyaml"
  depends_on "python@3.15"

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/05/8e/961c0007c59b8dd7729d542c61a4d537767a59645b82a0b521206e1e25c2/pyyaml-6.0.3.tar.gz"
    sha256 "d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    # Use default theme instead of `sphinx_rtd_theme`.
    # Avoid adding `sphinx_rtd_theme` PyPI package as
    # we don't need HTML docs
    inreplace "docs/conf.py" do |s|
      s.gsub! "html_theme = 'sphinx_rtd_theme'", "html_theme = 'default'"
      s.gsub! "sphinx_rtd_theme", "sphinx.ext.autodoc"
    end

    system "make", "-C", "docs", "man", "SPHINXBUILD=#{formula_opt_bin("sphinx-doc")}/sphinx-build"
    man1.install "docs/_build/man/yamllint.1"
  end

  test do
    (testpath/"bad.yaml").write <<~YAML
      ---
      foo: bar: gee
    YAML
    output = shell_output("#{bin}/yamllint -f parsable -s bad.yaml", 1)
    assert_match "syntax error: mapping values are not allowed here", output

    (testpath/"good.yaml").write <<~YAML
      ---
      foo: bar
    YAML
    assert_empty shell_output("#{bin}/yamllint -f parsable -s good.yaml")
  end
end
