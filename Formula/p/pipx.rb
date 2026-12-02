class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/78/30/aaa440f5c8e4ded99cb6ad6d65415fdcca427a486c1bd867a44b4118ccc3/pipx-1.19.2.tar.gz"
  sha256 "dad00de58d824001ad9951e42066ff2d65cf44a67073097fa39c5848258d75dc"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "35239b7ac6d60e7ee44bb221c33fceb54385b19840ec19c89c62635ab97fde71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e7b706e572fd58ea89510a9d1aac913fdce3ec002da3cea6256705fce420453"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e7b706e572fd58ea89510a9d1aac913fdce3ec002da3cea6256705fce420453"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3e7b706e572fd58ea89510a9d1aac913fdce3ec002da3cea6256705fce420453"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b6e92fa02df4d7ef05b1979ed8c7883cbe3b81094b8e59721b7acf6981ee8b16"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b6e92fa02df4d7ef05b1979ed8c7883cbe3b81094b8e59721b7acf6981ee8b16"
  end

  depends_on "python@3.15"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/19/0d/ca63f1b8b706c70590d0a4acc9c3c94ea8ed4dd9c83b4f7af195868abe76/argcomplete-3.8.0.tar.gz"
    sha256 "0114d634013e11ac92cc329b3a7d886c3506e98ddc7bb23c99b1782aacc8b8bd"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/b2/de/99f4266dc2b97503fe35af46d4bf54ea4d434bc322992103145c9de7da95/filelock-4.3.2.tar.gz"
    sha256 "4f0a21c70447782453c06bb20a9863ee385ead1abaef22049af79289496851b3"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "userpath" do
    url "https://files.pythonhosted.org/packages/d5/b7/30753098208505d7ff9be5b3a32112fb8a4cb3ddfccbbb7ba9973f2e29ff/userpath-1.9.2.tar.gz"
    sha256 "6c52288dab069257cc831846d15d48133522455d4677ee69a9781f11dbefd815"
  end

  # downloads wheels during build and test
  deny_network_access! :postinstall

  def install
    # Avoid Cellar path reference, which is only good for one version.
    inreplace "src/pipx/interpreter.py", "return str(Path(sys.executable).resolve())",
                                         "return '#{python3}'"

    virtualenv_install_with_resources

    generate_completions_from_executable(libexec/"bin/register-python-argcomplete", "pipx",
                                         shell_parameter_format: :arg)
  end

  test do
    assert_match "PIPX_HOME", shell_output("#{bin}/pipx --help")
    system bin/"pipx", "install", "csvkit"
    assert_path_exists testpath/".local/bin/csvjoin"
    system bin/"pipx", "uninstall", "csvkit"
    refute_match "csvjoin", shell_output("#{bin}/pipx list")
  end
end
