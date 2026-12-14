class Psutils < Formula
  include Language::Python::Virtualenv

  desc "Utilities for manipulating PostScript documents"
  homepage "https://github.com/rrthomas/psutils"
  url "https://files.pythonhosted.org/packages/c0/c6/e0c7b1b9f7dc724d1c19ed607a21a6b8dbb3db8d30198bbee82d9bdbc773/psutils-3.3.18.tar.gz"
  sha256 "919009e207d0620897a564af64f1f4b598764afd2900f3a3facfdd219f06739b"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "3c68e93b2c3af4678012b2cedf57a678e0078a8b842af31924bce48631674b1e"
    sha256 cellar: :any_skip_relocation, all: "0ec40d30eeeba1e0e47666918b7e14a334e14ed26428b11c3fa897c21b3498a2"
  end

  depends_on "libpaper"
  depends_on "python@3.15"

  resource "puremagic" do
    url "https://files.pythonhosted.org/packages/a7/8d/4d60110e23f445e2dc106340f9bd5f422bb6c540f4fb21086d3ee44b52ab/puremagic-2.3.0.tar.gz"
    sha256 "b54e4a69dd37c50bacc879380f132382ab4e9a935529628c8975abcc73e10640"
  end

  resource "pypdf" do
    url "https://files.pythonhosted.org/packages/e5/d0/f3a47dbd3f5b0cb678f4b58f0ee38e44eb168b0a9f0e1b462fa946be5a43/pypdf-7.3.1.tar.gz"
    sha256 "b4ff1c72c540a8491e7bab197e34eb4f21db5d92e4c962a66b1cf4abf336e234"
  end

  resource "homebrew-test-ps", :test do
    url "https://raw.githubusercontent.com/rrthomas/psutils/e00061c21e114d80fbd5073a4509164f3799cc24/tests/test-files/psbook/3/expected.ps"
    sha256 "bf3f1b708c3e6a70d0f28af55b3b511d2528b98c2a1537674439565cecf0aed6"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    resource("homebrew-test-ps").stage testpath

    expected_psbook_output = "[4] [1] [2] [3] \nWrote 4 pages\n"
    assert_equal expected_psbook_output, shell_output("#{bin}/psbook expected.ps book.ps 2>&1")

    expected_psnup_output = "[1,2] [3,4] \nWrote 2 pages\n"
    assert_equal expected_psnup_output, shell_output("#{bin}/psnup -2 expected.ps nup.ps 2>&1")

    expected_psselect_output = "[1] \nWrote 1 pages\n"
    assert_equal expected_psselect_output, shell_output("#{bin}/psselect -p1 expected.ps test2.ps 2>&1")
  end
end
