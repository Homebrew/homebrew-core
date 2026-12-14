class EyeD3 < Formula
  include Language::Python::Virtualenv

  desc "Work with ID3 metadata in .mp3 files"
  homepage "https://eyed3.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/da/d7/e0be7e8d7fde661403f409ab7ee531b4aef1fcd4f2497fd37e612103a68c/eyed3-0.9.11.tar.gz"
  sha256 "da84a1a1998090a2fbb2fa5b396b97530b12093e537174f83121bd713a7df827"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/nicfit/eyeD3.git", branch: "0.9.x"

  bottle do
    manifest_sha256 "99179922af7b1a6e1c9ff9f2a2aec41e898e411941861bcb51a7c91b9f817cb2"
    sha256 cellar: :any_skip_relocation, all: "5ca0d384b813fc981808985bca8d35b30420875205027f53cb99cfcafac978ba"
  end

  depends_on "python@3.15"

  resource "deprecation" do
    url "https://files.pythonhosted.org/packages/5a/d3/8ae2869247df154b64c1884d7346d412fed0c49df84db635aab2d1c40e62/deprecation-2.1.0.tar.gz"
    sha256 "72b3bde64e5d778694b0cf68178aed03d15e15477116add3fb773e581f9518ff"
  end

  resource "filetype" do
    url "https://files.pythonhosted.org/packages/bb/29/745f7d30d47fe0f251d3ad3dc2978a23141917661998763bebb6da007eb1/filetype-1.2.0.tar.gz"
    sha256 "66b56cd6474bf41d8c54660347d37afcc3f7d1970648de365c102ef77548aadb"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    doc.install Dir["docs/*"]
  end

  test do
    cp test_fixtures("test.mp3"), testpath
    assert_match "No ID3 v1.x/v2.x tag found", shell_output("#{bin}/eyeD3 test.mp3 2>&1")
    system bin/"eyeD3", "--artist", "HomebrewYo", "--track", "37", "test.mp3"
    assert_match "artist: HomebrewYo", shell_output("#{bin}/eyeD3 test.mp3 2>&1")
  end
end
