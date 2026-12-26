class ThingsCli < Formula
  include Language::Python::Virtualenv

  desc "Read your Things app data from the command-line"
  homepage "https://github.com/thingsapi/things-cli"
  url "https://github.com/thingsapi/things-cli/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "48a5eeba0e8e1e5c5e97efc439181924db20eddd27d8a95c45881ae3c46e298f"
  license "Apache-2.0"
  head "https://github.com/thingsapi/things-cli.git", branch: "master"

  depends_on "python@3.15"

  pypi_packages package_name: "things-cli"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "things-py" do
    url "https://files.pythonhosted.org/packages/b2/61/be69a754376444f85bfd7ba41d820353fc1ed2759aef4ba3c3177f4757dd/things_py-1.1.0.tar.gz"
    sha256 "74da445f499dc647e01671a3aeebffb2e1b2c032cef98b6704dc21c6acb36d6f"
  end

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/things-cli --version")
  end
end
