class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/97/b9/cccde011c2a5ee4ff284e4ddac3c49b688d7378d94bc86de14ca35393468/pipx-1.19.4.tar.gz"
  sha256 "37beafe0c0b91e413ab3c1669c149b23f85341938210e69ce840a1a4d8cf15ba"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "d4dfb092489d30654f1e1d0c6e03acd7c4fc52cf30791aa9964682558185647c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7aeb10f94de5ffa1c2f46daf578db33aac934a55d8ebaf44affd7d02f4b31af0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7aeb10f94de5ffa1c2f46daf578db33aac934a55d8ebaf44affd7d02f4b31af0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7aeb10f94de5ffa1c2f46daf578db33aac934a55d8ebaf44affd7d02f4b31af0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f9edcb2d4342c3e83a8ef80f9442968d13b7fe8ee85c983de00426110402fd12"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f9edcb2d4342c3e83a8ef80f9442968d13b7fe8ee85c983de00426110402fd12"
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
    url "https://files.pythonhosted.org/packages/78/e9/5f5cb2638fb4c01226e0077354612cc4662bc41b89dbb4d7e9f9a2faa7b8/filelock-4.4.1.tar.gz"
    sha256 "d56f9fd017c8ca443c70e44615f6c7f02d7396d302520ea9f8af01ce646fc28b"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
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
