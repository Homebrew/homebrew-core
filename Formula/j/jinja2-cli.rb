class Jinja2Cli < Formula
  include Language::Python::Virtualenv

  desc "CLI for the Jinja2 templating language"
  homepage "https://github.com/mattrobenolt/jinja2-cli"
  url "https://files.pythonhosted.org/packages/e5/6e/6868b6b41c3d4255e5a782d83757690c9a8707379897270a67ab55ad960a/jinja2_cli-1.1.0.tar.gz"
  sha256 "07f59525f530f89e1e9c0f6578f6546089837630ccc3fcb0337d9d0ca22e0a48"
  license "BSD-2-Clause"

  bottle do
    manifest_sha256 "e8517e404e061b157e7bcd6d77234e32ba09ba630ced55f4dfccf28cd10dfd99"
    sha256 cellar: :any, arm64_golden_gate: "3418c5c5a86df44d46e03acd21e1ba57c1960d63c9d80f1c4ed2c4fecb739179"
    sha256 cellar: :any, arm64_tahoe:       "0407687b76ef7fe33098dc23e159062b3dbdc8d06e580c2dcb13b4b523eefdbc"
    sha256 cellar: :any, arm64_sequoia:     "63e88c7ca56631980cb724c8e3fecbc7730ebb68527a5049e455e6c57063925c"
    sha256 cellar: :any, arm64_linux:       "4e3da4d9ae5a7101e57680ee7cf59c4bd8844324d4e3ffbbd37b19b59dee5c5a"
    sha256 cellar: :any, x86_64_linux:      "28554a911aba53a229a75ca1c2f594c3516803cc27c71a60936af082ef157af4"
  end

  depends_on "rust" => :build
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages package_name: "jinja2-cli[yaml,toml,xml]"

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "xmltodict" do
    url "https://files.pythonhosted.org/packages/54/61/b6c2324063fb38759ba39902b4e534ed56aae81f19adc5a8c2cfe41dac86/xmltodict-1.1.1.tar.gz"
    sha256 "3a039b00d42d599c1d558cfde30e53b803f3cb4328631b56cd2b154f86998445"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jinja2 --version 2>&1")

    expected_result = <<~EOS
      The Beatles:
      - Ringo Starr
      - George Harrison
      - Paul McCartney
      - John Lennon
    EOS
    template_file = testpath/"my-template.tmpl"
    template_file.write <<~EOS
      {{ band.name }}:
      {% for member in band.members -%}
      - {{ member.first_name }} {{ member.last_name }}
      {% endfor -%}
    EOS
    template_variables_file = testpath/"my-template-variables.json"
    template_variables_file.write <<~JSON
      {
        "band": {
          "name": "The Beatles",
          "members": [
            {"first_name": "Ringo",  "last_name": "Starr"},
            {"first_name": "George", "last_name": "Harrison"},
            {"first_name": "Paul",   "last_name": "McCartney"},
            {"first_name": "John",   "last_name": "Lennon"}
          ]
        }
      }
    JSON
    output = shell_output("#{bin}/jinja2 #{template_file} #{template_variables_file}")
    assert_equal expected_result, output
  end
end
