class Snakefmt < Formula
  include Language::Python::Virtualenv

  desc "Snakemake code formatter"
  homepage "https://github.com/snakemake/snakefmt/"
  url "https://files.pythonhosted.org/packages/a1/90/471ec7ad47e1b1bb5ee73c52f8cdd92ad12a8cc62f211f9213e2d3ff0744/snakefmt-2.1.3.tar.gz"
  sha256 "60781855d652e09eb0fa17c7ef56cc60702f130f9f2b5ffe0824cbf31542fa81"
  license "MIT"
  head "https://github.com/snakemake/snakefmt.git", branch: "master"

  bottle do
    manifest_sha256 "9928e6004ce9dbbf74baec6c9133e97f8f13a41a165b7d297570a438ea14e368"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e017512905992ae58333270d50a6a14e8d166bd35edab93170b8f296f5fdd97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa48d330e8e7299cf5c68fc4b78f900c56704471b505485807e26e40844677d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73b74a2654dc94078d03b5a78b8be128d17eb79529233d4c5a6ebe40db9941a5"
    sha256 cellar: :any,                 arm64_linux:       "325e5cd0b485fae67efa3ced7e784c56f6276aee97d3eefe1a10feeb6ae9f8d9"
    sha256 cellar: :any,                 x86_64_linux:      "25894152624a99382865825a2cedfcf80fd6ca9c5d3c41811230d650001ad7a8"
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
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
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
