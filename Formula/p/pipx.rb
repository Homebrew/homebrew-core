class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/ce/6a/1dd0190e545033434b23204b066186150873a1a3bc0383f264dcd1c6a232/pipx-1.21.4.tar.gz"
  sha256 "7df50894d4f9cc5a0a7b0739fc9c4d9e23f22cb2443df880599a045f8f984391"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "17ae2688f2593ba75b4574d86bd62257cb766a3b316caf6e839b520b7cacb581"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3a653ed9907d4858c59a4398be6e857ef392df3c0a7128b205a7239862c99146"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a653ed9907d4858c59a4398be6e857ef392df3c0a7128b205a7239862c99146"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a653ed9907d4858c59a4398be6e857ef392df3c0a7128b205a7239862c99146"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cc22946b82ce8942d9880cc379bcdc1ee7b845af2b33b87d64e7ebea9cec3fd8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cc22946b82ce8942d9880cc379bcdc1ee7b845af2b33b87d64e7ebea9cec3fd8"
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
