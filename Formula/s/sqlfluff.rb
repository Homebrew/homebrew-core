class Sqlfluff < Formula
  include Language::Python::Virtualenv

  desc "SQL linter and auto-formatter for Humans"
  homepage "https://docs.sqlfluff.com/"
  url "https://files.pythonhosted.org/packages/b1/66/9745656de9d2dbdd6aec3e8838510f2095d4c9a4280f211dd5f6c5da1206/sqlfluff-4.6.1.tar.gz"
  sha256 "ef6a3021487ccb0827278bc97fb32afe953a2e275e3ad23ff42cdd0648aa798e"
  license "MIT"

  bottle do
    manifest_sha256 "caf7efd5cd16cb719f0a9dc65593b70cc0c0fbcc70bf529e558a98b897893b94"
    sha256 cellar: :any, arm64_golden_gate: "91635d69bd8635c7ce4bf7cf9c32a33a92c48f3d951ab99dc22bfa530b5b568f"
    sha256 cellar: :any, arm64_tahoe:       "4ad2aec885eefa67d70e7646f31749b3c66a3c02f1ed044826665107f157e130"
    sha256 cellar: :any, arm64_sequoia:     "686dc5bbc88cf0f5b2a6e4386955b249be6d18cee34952b4dab137e0dccea30f"
    sha256 cellar: :any, arm64_linux:       "bf1449a88feb9efc01f50273717593e791db94d6c4779d3ad87629e3644d71dc"
    sha256 cellar: :any, x86_64_linux:      "17d117193aaedb972053f6381a50ba46506b354a88ecd42282b47b8fde90ca1a"
  end

  depends_on "rust" => :build # for platformdirs
  depends_on "libyaml"
  depends_on "python@3.15"

  resource "chardet" do
    url "https://files.pythonhosted.org/packages/47/92/3d893ac5d338b9a9af34c5b517d77492dcea8a10254254eead4215a96f3f/chardet-7.7.0.tar.gz"
    sha256 "0ba38a05201b0abf7570c12d8af45c30b2af835bd5cc52bfc7105082eda82c1e"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "diff-cover" do
    url "https://files.pythonhosted.org/packages/bb/7c/2eacf48c132ca9a11e3186aaedc9d70b62b8abab4b9e911f7d57d74e5000/diff_cover-12.0.0.tar.gz"
    sha256 "2781d647f53f05745fda6e429de4de8d4c21acac423daa9914c94b564f5d4b83"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/a2/2d/ee27732f2e2f29a14cbeaebfb5ffd4cd35e1d4336116dfc868c66b8868e6/platformdirs-4.15.1.tar.gz"
    sha256 "37a065fca59e22cfaa8774a1782e1583323c7675f6c2561f69a015d6669f6251"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/d0/26/2cd27250d7c1734919a02a3a4db7212e4ea3615ccf24109d9f5bc4258692/regex-2026.12.10.tar.gz"
    sha256 "85c33bab61df950b78b0084d72bd1ef636da68aaab453bd7a9852d3cbdb98c0f"
  end

  resource "tblib" do
    url "https://files.pythonhosted.org/packages/f4/8a/14c15ae154895cc131174f858c707790d416c444fc69f93918adfd8c4c0b/tblib-3.2.2.tar.gz"
    sha256 "e9a652692d91bf4f743d4a15bc174c0b76afc750fe8c7b6d195cc1c1d6d2ccec"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"sqlfluff", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sqlfluff --version")
    (testpath/"test.sql").write <<~SQL
      SELECT 1;
    SQL
    assert_match "All Finished!", shell_output("#{bin}/sqlfluff lint --dialect sqlite --nocolor #{testpath}/test.sql")
  end
end
