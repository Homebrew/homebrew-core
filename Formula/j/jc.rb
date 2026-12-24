class Jc < Formula
  include Language::Python::Virtualenv

  desc "Serializes the output of command-line tools to structured JSON output"
  homepage "https://github.com/kellyjonbrazil/jc"
  url "https://files.pythonhosted.org/packages/2d/b7/bd8f93aecfff2cf7b24200b28cc50c565a34e16ace1583749308105c7ed8/jc-1.27.0.tar.gz"
  sha256 "6645a322672d4b8811f9b8ad09665b9463b6f388d5e916e2a2d9fc4b43ba3ec0"
  license "MIT"

  bottle do
    manifest_sha256 "953e2a92a364efbc1e13b56be0f7ba655fa165511294646dbc50a52c58578041"
    sha256 cellar: :any_skip_relocation, all: "565dd88a98c0333036935935dfa83ac0ebd8bbea63cb0501ca6b80b7cf0982b2"
  end

  depends_on "libyaml"
  depends_on "python@3.15"

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "ruamel-yaml" do
    url "https://files.pythonhosted.org/packages/c7/3b/ebda527b56beb90cb7652cb1c7e4f91f48649fbcd8d2eb2fb6e77cd3329b/ruamel_yaml-0.19.1.tar.gz"
    sha256 "53eb66cd27849eff968ebf8f0bf61f46cdac2da1d1f3576dd4ccee9b25c31993"
  end

  resource "xmltodict" do
    url "https://files.pythonhosted.org/packages/54/61/b6c2324063fb38759ba39902b4e534ed56aae81f19adc5a8c2cfe41dac86/xmltodict-1.1.1.tar.gz"
    sha256 "3a039b00d42d599c1d558cfde30e53b803f3cb4328631b56cd2b154f86998445"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    man1.install "man/jc.1"
    generate_completions_from_executable(bin/"jc", "--bash-comp", shells: [:bash], shell_parameter_format: :none)
    generate_completions_from_executable(bin/"jc", "--zsh-comp", shells: [:zsh], shell_parameter_format: :none)
  end

  test do
    assert_equal "[{\"header1\":\"data1\",\"header2\":\"data2\"}]\n",
                  pipe_output("#{bin}/jc --csv", "header1, header2\n data1, data2")
  end
end
