class Zensical < Formula
  include Language::Python::Virtualenv

  desc "Modern static site generator by the Material for MkDocs team"
  homepage "https://zensical.org/docs/"
  url "https://files.pythonhosted.org/packages/a8/84/69ce8c69b7c67fcf679a427cfeb2e89837fdeaa0c12c207e0aeba2506958/zensical-0.1.6.tar.gz"
  sha256 "d8596afd707c5ba6479e0ccb829a43718120c4bb943d6cb55f94a8d5494b8108"
  license "MIT"

  bottle do
    manifest_sha256 "321196fc19d3e63b76a0fb336928647d31abfde77b79abfd201fa0046edefb12"
    sha256 cellar: :any, arm64_golden_gate: "5e55ae0f8d85209b2696edc6cd19207ec809593b95a8c41af19b894fa63b117a"
    sha256 cellar: :any, arm64_tahoe:       "169a10fa24b1ec355547880d10cdad724d1904fa4b4b8408bf2f5bc6ab3a330c"
    sha256 cellar: :any, arm64_sequoia:     "0339784d04997513282ec44ddd073d939bc8cdcca3456fab7010146a9aa56851"
    sha256 cellar: :any, arm64_linux:       "71921b3b4fcfe2391882086b8c16bd822ba35e9bf3fe33fde989a3d384cc4b98"
    sha256 cellar: :any, x86_64_linux:      "8894e9bd6e490e6d1a70d466d953f3378b58962fb30980ecf0e259c2df180caf"
  end

  depends_on "rust" => :build
  depends_on "libyaml"
  depends_on "python@3.15"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markdown" do
    url "https://files.pythonhosted.org/packages/1c/ff/8644daa33bfdf552c9cfec8d1fc2c690f57a347808f62c406ac6557329c2/markdown-3.11.4.tar.gz"
    sha256 "c911a757f33d64a2578bed2d20c57e007b2aedd8a67bceabd593b31143d54ead"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pymdown-extensions" do
    url "https://files.pythonhosted.org/packages/fc/68/6da10ec6620ea74b621437f2d20df2e96f1c44dc3976c7136de4ebd0cc68/pymdown_extensions-13.1.2.tar.gz"
    sha256 "724701395585d027fb18a6ad3377636570bac4f2917ed809f06cbc811d7e60bb"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/b0/78/9ad63712633ed3ab5cc1a648d863d7e7da371e9425e209555a0fe711b695/tomli-2.5.0.tar.gz"
    sha256 "264507556cd8b8c8e7c6ee037cdf443a463f03f4c958e57195e3d369711b8ff6"
  end

  resource "zensical-ui" do
    url "https://files.pythonhosted.org/packages/c9/a3/3b877979fda1fd1156dba241c3fd03a4c580319ab1d193c07ab3adcc183b/zensical_ui-0.0.45.tar.gz"
    sha256 "d894cc122af985b27631336d7220a54fe2ecfc809fc52125d467d6b0dee46503"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"zensical", shell_parameter_format: :click)
  end

  test do
    (testpath/"zensical.toml").write <<~TOML
      [project]
      site_name = "MkLorum"
      nav = [
        { "Home" = "index.md" }
      ]
    TOML
    mkdir testpath/"docs"
    (testpath/"docs/index.md").write <<~MARKDOWN
      # A heading

      And some deeply meaningful prose.
    MARKDOWN
    system bin/"zensical", "build", "--clean", "--strict"
    assert_match "deeply meaningful prose", (testpath/"site/index.html").read
    assert_match version.to_s, shell_output("#{bin}/zensical --version")
  end
end
