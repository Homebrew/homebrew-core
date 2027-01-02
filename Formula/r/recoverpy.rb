class Recoverpy < Formula
  include Language::Python::Virtualenv

  desc "TUI to recover overwritten or deleted data"
  homepage "https://github.com/PabloLec/recoverpy"
  url "https://files.pythonhosted.org/packages/dc/ca/e57c18a3ca96e37f96191739702aa090609dd2db825fddeeae4071688c86/recoverpy-3.0.0.tar.gz"
  sha256 "39b909c7da4894c770bf4112560309db9f28177b65146412d9de1860b73bd926"
  license "GPL-3.0-or-later"
  head "https://github.com/PabloLec/recoverpy.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "06bd6243658d95023dde13742b850ad66b492bf62bef9c5b5dc9be5999a4f2cb"
    sha256 cellar: :any_skip_relocation, all: "e62a1f3d777266392635e2ee6fcd5392da05ee8f1ff5384e2b2dff79536521b9"
  end

  depends_on :linux
  depends_on "python@3.15"

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/eb/8a/96f4a7347bf753e2b383d4b6234ad3a913549015472884c85ff3705b6663/linkify_it_py-2.2.3.tar.gz"
    sha256 "a0b0f5a80780d0898e414976c3f1aebba64247f2cdcefaa3f9565a8e1af7a767"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/29/89/fdbd5e6b47375564709eacb00d1c546e5f707d2a4e834e40ba8e7f77460d/mdit_py_plugins-0.8.0.tar.gz"
    sha256 "7a6e8cfb7e01906ea60ac6d81b2375090a06e32484fcf2f6aa55dd56b00c3c26"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "textual" do
    url "https://files.pythonhosted.org/packages/00/21/39a76b01bd5eea82a04baaca7580e105d8c59450df03998345bb2cfb307b/textual-8.2.8.tar.gz"
    sha256 "3f106a9fbc73e39dd266c9712432087de78a6d644084c7c241d6a25c3169115b"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    with_test_process(bin/"recoverpy") do
      sleep 2
    end
  end
end
