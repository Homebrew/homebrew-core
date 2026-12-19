class Pipx < Formula
  include Language::Python::Virtualenv

  desc "Execute binaries from Python packages in isolated environments"
  homepage "https://pipx.pypa.io"
  url "https://files.pythonhosted.org/packages/74/02/a3a664ece986b016d0e6f15c93f316804801a2fc2709354def507de7a828/pipx-1.21.8.tar.gz"
  sha256 "2ebcd0bf832eaed1fb5655ba1b975486468c6ebc67296b4965e1b2d90c565d20"
  license "MIT"
  head "https://github.com/pypa/pipx.git", branch: "main"

  bottle do
    manifest_sha256 "6e0032869a3e9f816f0aee7bc645d2b6d6d8ea98e3acc8ffa28392e32accde23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ca8bb994c750c3947d279a0a59324eca3ac95bf48e697960776b6857b8d3537"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ca8bb994c750c3947d279a0a59324eca3ac95bf48e697960776b6857b8d3537"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ca8bb994c750c3947d279a0a59324eca3ac95bf48e697960776b6857b8d3537"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6d8adc862f46a13d1ff92abe95312a981514b00a67c6d7a50568caba918cd37f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6d8adc862f46a13d1ff92abe95312a981514b00a67c6d7a50568caba918cd37f"
  end

  depends_on "rust" => :build # for filelock > python-sbom-backend > uv_build > maturin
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
