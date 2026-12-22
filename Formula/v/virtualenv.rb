class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/d8/fe/7ffc0db3b7c8b7e0dcfbfd5e4299022eaf6d49dcb826fd7fb3e614bce2ba/virtualenv-21.19.0.tar.gz"
  sha256 "123b198e16bd4700b02c01513d1c3c4e97fb0efb19cdb76c434bb1a3585e9d05"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "24593024729e52d1d18a907fdb1468bdd1b3dea4dce79db2f5fa310340e08081"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7ec370d5d8bb83d88762cfc3edd433fed8bd4d0522f95abaec11e0dd2193d4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c7ec370d5d8bb83d88762cfc3edd433fed8bd4d0522f95abaec11e0dd2193d4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c7ec370d5d8bb83d88762cfc3edd433fed8bd4d0522f95abaec11e0dd2193d4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b536840d705a41ce63c04ce6fe1dee3d7d875cf1a020083771bad6a087f0a958"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b536840d705a41ce63c04ce6fe1dee3d7d875cf1a020083771bad6a087f0a958"
  end

  depends_on "rust" => :build # for filelock > python-sbom-backend > uv_build > maturin
  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/e1/5a/5bdcce1c2256e39a5d0c9e67f3bfaccdf86d951b418b2efc8736a2a700e0/filelock-4.6.2.tar.gz"
    sha256 "0b1f2853ba8e2497316a5c8df19f02c2d658d3c4374a24206a5c8a0b071f874a"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/b3/c8/49f28623dd01ac964e3410155d73a4c08fc425aa8597343e23e003a76284/python_discovery-1.9.14.tar.gz"
    sha256 "fe8ef14fa0cf529ff55f3a97b3b7bb271b736195cc51446fb1ba293be46d0062"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    system bin/"virtualenv", "venv_dir"
    assert_match "venv_dir", shell_output("venv_dir/bin/python -c 'import sys; print(sys.prefix)'")
  end
end
