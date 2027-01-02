class Zensical < Formula
  include Language::Python::Virtualenv

  desc "Modern static site generator by the Material for MkDocs team"
  homepage "https://zensical.org/docs/"
  url "https://files.pythonhosted.org/packages/2e/46/0dd91a949c23b23002b4cc5fc9fc886b40229a49613dac8c3a35dab7b527/zensical-0.1.8.tar.gz"
  sha256 "6fe2fd4ec62ee6bfd318cb16714aa7657a8b658155d655c0891c5a236c1ea0f8"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "620b75d6c1c2ed33bf7993a8907002ca517e29fdfa12f3075d8d631b73388ba7"
    sha256 cellar: :any, arm64_golden_gate: "82179d7040310825cbc4d15932094c22a98e2bbee473cc94716b78b2198526c8"
    sha256 cellar: :any, arm64_tahoe:       "f88a20e798adb025587e1fecaf8191002a62db8e03da08a2003bc5386cec8a8a"
    sha256 cellar: :any, arm64_sequoia:     "37e30707f09c75ac7d49aea2d90db56615c7b2538259cc7f848095df5a45b5eb"
    sha256 cellar: :any, arm64_linux:       "465be27e21c241c27d5624209bad1d2ccbf8a701d85370d400b92dc9eda102f8"
    sha256 cellar: :any, x86_64_linux:      "8b6c901ff06cd3ede091156a49451744f15f18e7baed3317e63c21f279e69a2a"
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
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "pymdown-extensions" do
    url "https://files.pythonhosted.org/packages/1b/b6/fd79438df9133195989c368474e765b5b2d5d9a7a9dd153bf6913901f4e2/pymdown_extensions-14.0.1.tar.gz"
    sha256 "5fd246a805a10c0e79f3ef3b9348c06d6554800d02e782b3434c28b7df892331"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/b0/78/9ad63712633ed3ab5cc1a648d863d7e7da371e9425e209555a0fe711b695/tomli-2.5.0.tar.gz"
    sha256 "264507556cd8b8c8e7c6ee037cdf443a463f03f4c958e57195e3d369711b8ff6"
  end

  resource "zensical-ui" do
    url "https://files.pythonhosted.org/packages/c0/01/3b203cf83a7ba939b29a6ddd2f11f779e4f61279319f2dbcb30ad6caf2c9/zensical_ui-0.0.47.tar.gz"
    sha256 "a5c27fec1f7e26040f59621121afbea857bf0a836a47bee650a02701ec60c6ec"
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
