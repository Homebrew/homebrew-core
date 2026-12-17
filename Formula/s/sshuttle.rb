class Sshuttle < Formula
  include Language::Python::Virtualenv

  desc "Proxy server that works as a poor man's VPN"
  homepage "https://github.com/sshuttle/sshuttle"
  url "https://files.pythonhosted.org/packages/a8/40/958254d5c3e24b11e4d25a6be8075cbbc8c968c2d8d11664e9283838eee5/sshuttle-2.1.0.tar.gz"
  sha256 "6cf782cfe8d25ddb55fc0b27cfaa141fef519e3189153df2f3e06c0932344804"
  license "LGPL-2.1-or-later"
  head "https://github.com/sshuttle/sshuttle.git", branch: "master"

  bottle do
    manifest_sha256 "982fdce3f2f010b87e019f92ace7f3a17392469a5f34ff45a93a82db55d08851"
    sha256 cellar: :any_skip_relocation, all: "2aa01eff9a7fe4de1a3d3be40e6ab64ed8b2fc5a52e27670d5a1a1ea6c2324d1"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    # Building the docs requires installing
    # markdown & BeautifulSoup Python modules
    # so we don't.
    virtualenv_install_with_resources
  end

  test do
    system bin/"sshuttle", "-h"
  end
end
