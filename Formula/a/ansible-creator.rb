class AnsibleCreator < Formula
  include Language::Python::Virtualenv

  desc "CLI tool for scaffolding Ansible Content"
  homepage "https://ansible.readthedocs.io/projects/creator/"
  url "https://files.pythonhosted.org/packages/6f/e8/94dcf7ef40fd25ed5ca8eba7da9016228b7c2ce9a34b55fa11cf28d56682/ansible_creator-26.12.0.tar.gz"
  sha256 "7fe95779ed08c90a4bdbfe6110a21c52afc21b9af97de0bb2cc6b2bdcc4f191b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "01401aefd8266b9cfc5ffe399c109988321514e5794f92f0c7bd3b8a15e6423f"
    sha256 cellar: :any, arm64_golden_gate: "a06c56830f4e80a897592dcc5d0b5133a86407e5e94685ed49a54522d6258041"
    sha256 cellar: :any, arm64_tahoe:       "ae1aaa9fb50b059bea890db1bf239667e3a136d139b746ce78b37f29a1078162"
    sha256 cellar: :any, arm64_sequoia:     "ac9bd31506abb9d5abc31043d7447f01c97a306677a2df6c1e4e031b459c9211"
    sha256 cellar: :any, arm64_linux:       "f3a848ecb0e62147a92cb49a17f8052db59b35e982432d761c4ca7fd24dfdd36"
    sha256 cellar: :any, x86_64_linux:      "fc35c88b1bbc5d62b51ff8c608e907253e6784d31f1b4cd6899fa0b1d0541a19"
  end

  depends_on "libyaml"
  depends_on "python@3.15"

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    ENV["ANSIBLE_REMOTE_TEMP"] = testpath/"tmp"
    system bin/"ansible-creator", "init", "examplenamespace.examplename",
      "--init-path", testpath/"example"
    assert_path_exists testpath/"example/galaxy.yml"

    assert_match version.to_s, shell_output("#{bin}/ansible-creator --version")
  end
end
