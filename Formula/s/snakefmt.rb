class Snakefmt < Formula
  include Language::Python::Virtualenv

  desc "Snakemake code formatter"
  homepage "https://github.com/snakemake/snakefmt/"
  url "https://files.pythonhosted.org/packages/de/31/f1dc8274909a0b83a348df09996a3661cb82f2e6d3a8167b515c00632ae0/snakefmt-2.1.1.tar.gz"
  sha256 "f620cc535c4b2f95a133940f4b0c94247d3df38a29dac332367b53430d7e3181"
  license "MIT"
  head "https://github.com/snakemake/snakefmt.git", branch: "master"

  bottle do
    manifest_sha256 "9dfb2fa778b6b17efefb2acdfae6898819252da5a13cc90a92dbf0442c081e79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "094eef4b5ef55ec5a2e0b01c7a4a9daaecb00e24b883e77ce70c656576357998"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c62236eac0e42f0d20edbea104b49f0ed672d2e06154c1e7a9181a58c36458c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f19413dbfada28cd63cd1d0a004eb44425f1632614029d48c8bde44d2573a5d"
    sha256 cellar: :any,                 arm64_linux:       "b67f888cd2b94f1778bc900c961d421723ca250359a6e536e1686e7b6d97b81b"
    sha256 cellar: :any,                 x86_64_linux:      "1e7efe74faca36fe946e17e368a3112cc0183c3fd788ddd93e2fded322b51498"
  end

  depends_on "rust" => :build # pytokens -> mypy -> ast-serialize
  depends_on "python@3.15"

  resource "black" do
    url "https://files.pythonhosted.org/packages/ae/75/6e8df782e8cb88333caac12ec491cd45e350acb6829d6287015fa0f2257e/black-26.12.0.tar.gz"
    sha256 "2b60cd9e63f3d3e792766392fcefc6319a5d061d087a923e4d794df908c53824"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "mypy-extensions" do
    url "https://files.pythonhosted.org/packages/d0/6f/43edf3be2748d0e40974a5ee046a8bb4c9961a4bdd3e7d5c6dcbf32d1af6/mypy_extensions-1.2.0.tar.gz"
    sha256 "c6e275a07f1c2fc096b62940452d0eaa3f3af7de45d704787866240a7c6d5a51"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d5/be/01f40680d6981259c43e296bcd52145da40fdeca1899878df8c744165430/platformdirs-4.14.10.tar.gz"
    sha256 "4c3da89ceb5c706064290a7c1e38bda618f8efeeecb10b738312a35ed6d9e2f0"
  end

  resource "pytokens" do
    url "https://files.pythonhosted.org/packages/b6/34/b4e015b99031667a7b960f888889c5bd34ef585c85e1cb56a594b92836ac/pytokens-0.4.1.tar.gz"
    sha256 "292052fe80923aae2260c073f822ceba21f3872ced9a68bb7953b348e561179a"
  end

  resource "shfmt-py" do
    url "https://files.pythonhosted.org/packages/91/5e/3121a3f4232a7d1177a844395d28b3ad63a2f96261141da37ed17b2e4f8e/shfmt_py-4.3.0.tar.gz"
    sha256 "a4b8d7f7deed0e20d06307662152a870334233fbcbe34c7886cc8ec99e98964d"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"snakefmt", shell_parameter_format: :click)
  end

  test do
    test_file = testpath/"Snakefile"
    test_file.write <<~EOS
      rule testme:
          output:
               "test.out"
          shell:
               "touch {output}"
    EOS
    test_output = shell_output("#{bin}/snakefmt --check #{test_file} 2>&1", 1)
    assert_match "[INFO] 1 file(s) would be changed 😬", test_output

    assert_match "snakefmt, version #{version}",
      shell_output("#{bin}/snakefmt --version")
  end
end
