class Virtualenv < Formula
  include Language::Python::Virtualenv

  desc "Tool for creating isolated virtual python environments"
  homepage "https://virtualenv.pypa.io/"
  url "https://files.pythonhosted.org/packages/d5/00/37ecaca63dad0ace0243ad9ff1ae4ca8ee3cf4ae4c23962c6c1dd2523393/virtualenv-21.18.0.tar.gz"
  sha256 "7ec29cfa141b0da1bf394a36a43b6ddecd9e479a60ea133881d4ffd8306968a4"
  license "MIT"
  head "https://github.com/pypa/virtualenv.git", branch: "main"

  bottle do
    manifest_sha256 "a8ec5723f53a2e2a8af82951945c9baa929636e685c45ed291f1923d3641c5a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d27f9df8540e2ce4654f7bfa6480eb16b2fef4a7889f7426df09d0e3b5df11c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d27f9df8540e2ce4654f7bfa6480eb16b2fef4a7889f7426df09d0e3b5df11c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d27f9df8540e2ce4654f7bfa6480eb16b2fef4a7889f7426df09d0e3b5df11c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "03058e1728bf09af74b6128ca8e6d346f4a12638db5883c84d53cbfff0572558"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "03058e1728bf09af74b6128ca8e6d346f4a12638db5883c84d53cbfff0572558"
  end

  depends_on "python@3.15"

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/12/dd/24042b44033a30ca2a7f5cf64ae40fd33b3469508dcc60844805a6c40467/filelock-4.6.0.tar.gz"
    sha256 "2551a23c23cc31420d022ffcbba97c6fc6999a1abb40a2ddeda38a72b91028c5"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/f3/8e/b120869a9fe1c7c171c924d51c0694b81d545c0eff4167d28729454956c7/platformdirs-4.15.0.tar.gz"
    sha256 "9eec30ef2018b9ce6c5644a64c9d87b3dbc2329dd759747bc61e5683238971c4"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/5b/f4/42324c93fbc6974fdb9ed5c830f07a372677c057e4ff80a59d7c67146c06/python_discovery-1.9.13.tar.gz"
    sha256 "b98141b02a8a1b4b8a29b382fd917b67e751df34fffcb63f05da98e1b46004f4"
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
