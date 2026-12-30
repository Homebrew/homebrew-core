class Jinja2Cli < Formula
  include Language::Python::Virtualenv

  desc "CLI for the Jinja2 templating language"
  homepage "https://github.com/mattrobenolt/jinja2-cli"
  url "https://files.pythonhosted.org/packages/e5/6e/6868b6b41c3d4255e5a782d83757690c9a8707379897270a67ab55ad960a/jinja2_cli-1.1.0.tar.gz"
  sha256 "07f59525f530f89e1e9c0f6578f6546089837630ccc3fcb0337d9d0ca22e0a48"
  license "BSD-2-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "a53a035739d3cb0ecd9fc091becbc39740efe4c179692c84020a125e79e35a01"
    sha256 cellar: :any, arm64_golden_gate: "e3a373d7f7fb80aec73ec26a334e742b179a7fbe5ad4ca5c300ea59168000824"
    sha256 cellar: :any, arm64_tahoe:       "0e9f93450d68abc7749d8f680a2c30e39c6cbc7f56654626e3927d58ed502848"
    sha256 cellar: :any, arm64_sequoia:     "04fee8f85a04a7dcaf3e7be7a92d6e5aac69984a5e687e83417afd51217861d5"
    sha256 cellar: :any, arm64_linux:       "f311cd7eda501eb59b74ffdff9cfaaff5739ffd9ba52c0c5ce6e8583647bd32c"
    sha256 cellar: :any, x86_64_linux:      "3435220927986ad31d224f97c098c71e4f13dd073c0b4ad40c1e83de4bdfacfd"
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
