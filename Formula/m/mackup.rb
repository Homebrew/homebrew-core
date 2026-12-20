class Mackup < Formula
  include Language::Python::Virtualenv

  desc "Keep your Mac's application settings in sync"
  homepage "https://github.com/lra/mackup"
  url "https://files.pythonhosted.org/packages/d7/76/f5ed7aac1c36f28fe07e9f3b60f8735ceef0268e388cf13109fcc17db164/mackup-0.12.0.tar.gz"
  sha256 "0d9b35ef61bdee2cdc8971f3e577eac9dfa8526e4fbba2c469a15cfb522f1171"
  license "GPL-3.0-or-later"
  head "https://github.com/lra/mackup.git", branch: "master"

  bottle do
    manifest_sha256 "959661f4f3f1dae5957468881bbfe967076f298f9b5cdf109500d5a55becfe30"
    sha256 cellar: :any_skip_relocation, all: "a096f8741ae1d4df9924c35bddd462a786bad66bce46e742bbd4ae11aae8405c"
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
