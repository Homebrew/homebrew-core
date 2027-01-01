class Jsbeautifier < Formula
  include Language::Python::Virtualenv

  desc "JavaScript unobfuscator and beautifier"
  homepage "https://beautifier.io"
  url "https://files.pythonhosted.org/packages/bd/77/324f444e23c672ac5fd3853cebebc81a4f3c279085c774b6d0ed37a4d835/jsbeautifier-2.1.0.tar.gz"
  sha256 "4efabe5c228f4c97f5ee6ca0a9c5699cc8bbf46e0858954621621ac43ac472ff"
  license "MIT"

  bottle do
    manifest_sha256 "36462aad521105609009955da3acd42c2370edd52376dd72e33cee8004be81cb"
    sha256 cellar: :any_skip_relocation, all: "95354c07fc5cdd8b6f89b97ada5f246e624cfaf2dd930ea1475de8f81f57c458"
  end

  depends_on "python@3.15"

  conflicts_with "js-beautify", because: "both install `js-beautify` binaries"

  resource "editorconfig" do
    url "https://files.pythonhosted.org/packages/88/3a/a61d9a1f319a186b05d14df17daea42fcddea63c213bcd61a929fb3a6796/editorconfig-0.17.1.tar.gz"
    sha256 "23c08b00e8e08cc3adcddb825251c497478df1dada6aefeb01e626ad37303745"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    javascript = "if ('this_is'==/an_example/){of_beautifier();}else{var a=b?(c%d):e[f];}"
    assert_equal <<~JAVASCRIPT.chomp, pipe_output(bin/"js-beautify", javascript)
      if ('this_is' == /an_example/) {
          of_beautifier();
      } else {
          var a = b ? (c % d) : e[f];
      }
    JAVASCRIPT
  end
end
