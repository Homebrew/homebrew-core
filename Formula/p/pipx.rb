class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/37/4d/7ba1ff893abbe968d44504336a65210dccf05c8946bd7c9812d78c5f9727/pipx-1.21.1.tar.gz"
  sha256 "f66cbf312a784fdfbe42d9a83f5ffc1388d671fe021e2febe3e15cc8174ba044"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "bf14a65845776eccc86ad369d870e062553469da31d6c1f4e48cfc531771d2fe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e031c769c3a5afbe1cf0307173aa5a4f6881ab50a106341ad4b243944b46cf1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e031c769c3a5afbe1cf0307173aa5a4f6881ab50a106341ad4b243944b46cf1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e031c769c3a5afbe1cf0307173aa5a4f6881ab50a106341ad4b243944b46cf1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0c983451a7bc8e9fc06b2594cefcefe954b05eca7ebdb125ca017fda07e10a0b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0c983451a7bc8e9fc06b2594cefcefe954b05eca7ebdb125ca017fda07e10a0b"
  end

  depends_on "python@3.15"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/5b/cb/cfe53c9a30fdd57bc0bf69b8b25cf3f7b136e871ea381282cf8a77c3da3d/argcomplete-3.9.1.tar.gz"
    sha256 "d69812b827ca8e5fb8fdac2c2732660f23bc5aa79ff2311379ae4d0c547abbe0"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/62/2b/b397e0df0d9245c76d36a1cf494542bf4740cdfef8ffa9740cf7021e296d/filelock-4.5.1.tar.gz"
    sha256 "12898bdcbcf55f9e8aaca891edb9d8005cec14e6526e5f8e76d35046e168d405"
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
