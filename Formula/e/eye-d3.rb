class EyeD3 < Formula
  include Language::Python::Virtualenv

  desc "Work with ID3 metadata in .mp3 files"
  homepage "https://eyed3.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/cf/96/4199a6fabcc16cd960d2b9ae403be2450a37b87ac700b2ed463b9c0df896/eyed3-0.9.10.tar.gz"
  sha256 "829e92f22789259ebf91421374ae61033a03b8b2c4534d6d1b1d056059067dd1"
  license "GPL-3.0-or-later"
  compatibility_version 1
  head "https://github.com/nicfit/eyeD3.git", branch: "0.9.x"

  bottle do
    rebuild 1
    manifest_sha256 "f88aed1bbb505543ca28f991962eace1c8c5b778b663845b91c8dcaf990cf27c"
    sha256 cellar: :any_skip_relocation, all: "142ba7fcb3a819564420acfff7c4c0eca80fab07ab32a5bc2d78cf699a2fe9d3"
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
