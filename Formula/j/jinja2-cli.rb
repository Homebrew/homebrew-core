class Jinja2Cli < Formula
  include Language::Python::Virtualenv

  desc "CLI for the Jinja2 templating language"
  homepage "https://github.com/mattrobenolt/jinja2-cli"
  url "https://files.pythonhosted.org/packages/3c/49/060b8e72f04fdd8477b5a9b3ccf275b9a7edfaebe529817d0b1c6c0ea823/jinja2_cli-1.1.1.tar.gz"
  sha256 "1faf8c4d8dd11a391f5e76002ec4ca5c986e49dac28a6984c05a563e82ee45f1"
  license "BSD-2-Clause"

  bottle do
    manifest_sha256 "f66b5bb4a5c19b886fb3caeeee62a5bc1df1d330b00014cf3bb0be27c75b41e0"
    sha256 cellar: :any, arm64_golden_gate: "ce2848810baa74e151d2b5ac07c65635f0047485e2f97ad68702983d7556334f"
    sha256 cellar: :any, arm64_tahoe:       "fe3b81c65a8649c0d36601ae4b2b64134f49a6c56dfa351f57b590eb47341517"
    sha256 cellar: :any, arm64_sequoia:     "671a26774d42b15baec7d2cfd5f7e751aa995eb7084f11dcecc13b08967e2212"
    sha256 cellar: :any, arm64_linux:       "4e21e1443aa79227390721ff8e03010b9df429124c099df84a3673ad44d8dfba"
    sha256 cellar: :any, x86_64_linux:      "3a5565aaa0846d546ed49e6c502784068429405c3ba829b39bf380c31ad8c7db"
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
