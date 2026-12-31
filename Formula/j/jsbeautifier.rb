class Jsbeautifier < Formula
  include Language::Python::Virtualenv

  desc "JavaScript unobfuscator and beautifier"
  homepage "https://beautifier.io"
  url "https://files.pythonhosted.org/packages/bd/77/324f444e23c672ac5fd3853cebebc81a4f3c279085c774b6d0ed37a4d835/jsbeautifier-2.1.0.tar.gz"
  sha256 "4efabe5c228f4c97f5ee6ca0a9c5699cc8bbf46e0858954621621ac43ac472ff"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "f60fc02552fe8ec53d230c7aae895310ac11d64d477cdf4e868467e29d28c79f"
    sha256 cellar: :any_skip_relocation, all: "cfb7f587cfe2ee456f8f27a32d269fdc17fdaf6d889cc563a66a14a75ffd7b57"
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
