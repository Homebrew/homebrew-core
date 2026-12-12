class Mackup < Formula
  include Language::Python::Virtualenv

  desc "Keep your Mac's application settings in sync"
  homepage "https://github.com/lra/mackup"
  url "https://files.pythonhosted.org/packages/f4/37/3bd9762c3d373a44f8f893c7adeadbd03be713aeac5a973aa16c53f69830/mackup-0.11.4.tar.gz"
  sha256 "aabdf31c42301051f4a3452e87b83d52e767e9b347e1b59869300b6df64d3cdb"
  license "GPL-3.0-or-later"
  head "https://github.com/lra/mackup.git", branch: "master"

  bottle do
    manifest_sha256 "09ca74c452eeb8495f615fcb7da85b30313d14d34a9c7a8e1676fa41e85874d2"
    sha256 cellar: :any_skip_relocation, all: "6d0aae67c4ddb48abaab98139067e94bc54392d595771508a37844d6d6c86f8e"
  end

  depends_on "python@3.15"

  resource "docopt-ng" do
    url "https://files.pythonhosted.org/packages/e4/50/8d6806cf13138127692ae6ff79ddeb4e25eb3b0bcc3c1bd033e7e04531a9/docopt_ng-0.9.0.tar.gz"
    sha256 "91c6da10b5bb6f2e9e25345829fb8278c78af019f6fc40887ad49b060483b1d7"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    system bin/"mackup", "--help"
  end
end
