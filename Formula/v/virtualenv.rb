class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/9e/6c/e31a792707522130d4952a6a02c685514a31aee339bb88537badb39b021b/virtualenv-21.16.0.tar.gz"
  sha256 "7a8d8b57159e6db1079a22a0e18fde320ff542a007dabe14737eb9e3d3d232fc"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "dede58b1d28bb18972b1c390ee5341090059d5879fb2729c32d9ac7806283231"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d45789e8d97f8473e87623fad7a02c1d16e45f7aa4b83cda9c525d35ae1d5c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d45789e8d97f8473e87623fad7a02c1d16e45f7aa4b83cda9c525d35ae1d5c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d45789e8d97f8473e87623fad7a02c1d16e45f7aa4b83cda9c525d35ae1d5c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c9f9c3ce0be9a92581269d1e4bce6557cd02d44b281ab123ef7291576d6fd208"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c9f9c3ce0be9a92581269d1e4bce6557cd02d44b281ab123ef7291576d6fd208"
  end

  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/68/bc/d36966de7304047a1001a7559fbf266c464bb5d8cc85464536ef8c9bcc32/distlib-0.4.4.tar.gz"
    sha256 "ca4175b4ac7f71223cc30ed7248c45d2b38c2439d8ee6e498ab67ed63cf3508d"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/40/b8/a74f3f881abc18a1c5a79db682eeaef2913703dc9c1b7abb39b880285f5b/filelock-4.3.3.tar.gz"
    sha256 "91d2427a74e2a5e78a1c94fc348dc8803b5f3f64dc5d6e6bab10bad29278650f"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/ff/70/524200ff00d059fc41c264af018c275bbd7619ddf01698655acc50e989ee/python_discovery-1.9.10.tar.gz"
    sha256 "048422aae4cada8777488c9925f653e6831130016fa0809d6e07fa2c87df5dd1"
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
