class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/2b/0f/7e0a1e395ea1e2f01f476f866f5c83a3974a4da92da744025fd7c99e66e4/pipx-1.21.3.tar.gz"
  sha256 "3b165f46f63d6bc25a6619ca58ad71e6923e123338a9b483728ef92dee5c8f6d"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "4156db2fdbf5a1df6c7da8492b678bc356d222870060920fa2d795e6fc0f86ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e747dc4aca634482dca5ad1a235e1127a00c88c5c189b452106306fd8a7e5a16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e747dc4aca634482dca5ad1a235e1127a00c88c5c189b452106306fd8a7e5a16"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e747dc4aca634482dca5ad1a235e1127a00c88c5c189b452106306fd8a7e5a16"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b569fb5744e9f5c9267445cc43fee9afada8242d631817ae8039d5f42d74180"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3b569fb5744e9f5c9267445cc43fee9afada8242d631817ae8039d5f42d74180"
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
    url "https://files.pythonhosted.org/packages/95/a2/adc9a21c8f6de30a0851a76d169b1a46e0abf98decb4866fb23a8a742fd1/filelock-4.5.3.tar.gz"
    sha256 "d61a1ef06e7eb38e07eff592fc365bbb57e1811fc3f916cd571518a1f2743f60"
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
