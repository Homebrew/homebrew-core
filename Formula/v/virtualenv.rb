class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/5f/29/1a2afd47532a4cd4e86ca275ee25ef88e51450de129e8ab0844a3eff0a3a/virtualenv-21.17.5.tar.gz"
  sha256 "b72bad7321b6ef64c933d54c6249b6f1b33b5e69739a70426046f01dcc102622"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "0a7bcd244eaf47199860d78a6968430e7f6c9ba2bebcff3605bface1c06c7d94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d1de94dbb83bb4fb05edbb799adb1d137a0eac1134f472d192a20377aef40b41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1de94dbb83bb4fb05edbb799adb1d137a0eac1134f472d192a20377aef40b41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d1de94dbb83bb4fb05edbb799adb1d137a0eac1134f472d192a20377aef40b41"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8126d3fa413284c4870bc78fe53af363107d3dfb5c8a10794c55de96895f58b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b8126d3fa413284c4870bc78fe53af363107d3dfb5c8a10794c55de96895f58b"
  end

  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/4a/7e/52bf857e95fbad84c28d58fb33bcaa884dc64873c75a0e7604b301ad4bd7/filelock-4.5.2.tar.gz"
    sha256 "746171db62cdb82528ce0e20ba18bbc50b221cd46b65b124c78acca04fdae391"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/6a/8a/53cb3824e3537c053b38f0c6d7d7b4d3c51ef12dce3302a7827de2592ab2/python_discovery-1.9.12.tar.gz"
    sha256 "93619c779007782b254b76b3c1015707534eea8fc06e0a4a2ca9140c80671b4e"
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
