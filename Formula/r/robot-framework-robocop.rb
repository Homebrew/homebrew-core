class RobotFrameworkRobocop < Formula
  include Language::Python::Virtualenv

  desc "Static code analysis tool (linter) and code formatter for Robot Framework"
  homepage "https://robocop.dev"
  url "https://files.pythonhosted.org/packages/1f/4f/516e9f2f92798f2ed4258c7e725d38f0823dcc28830261e7227aac75468e/robotframework_robocop-9.6.1.tar.gz"
  sha256 "e8af7af978592f1040b875aeddecfca91fb2beb0369fc966c520c762dccc73fa"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ef1d32741f30fffa055985ac40a88304e08d982b5b27cc627a05785148c4cd4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5fba642d689be5cce387a1df4845b264a83eb7a49297ec84be518634198198b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b9abcb0844ca1b80e5187b7b710e77adbbbac24ac2a727f715d4b675d3785a2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b334a58bdf6878863587c1c4dd51c9366cdc7fa46b7c3cb289a18f9b0058cbf"
    sha256 cellar: :any,                 arm64_linux:       "09d1055935d2f3e8a04a551a20f489d196064943cd69660e29cee76cbebf7498"
    sha256 cellar: :any,                 x86_64_linux:      "d4d25394d12685cf92034e05d13a0e0fbe5fb55dee5fbb3f23ae0dff069b6e64"
  end

  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: "pydantic"

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "msgpack" do
    url "https://files.pythonhosted.org/packages/cc/52/1ec7ead2c7528bf3d1db73e886fa4df10f9e6f0eb7854a448b7090cfcef7/msgpack-1.2.4.tar.gz"
    sha256 "475c44e12f2a5de766a8448783f149c9b33f3f49b88953c6cd739a77d93c732c"
  end

  resource "pathspec" do
    url "https://files.pythonhosted.org/packages/5a/82/42f767fc1c1143d6fd36efb827202a2d997a375e160a71eb2888a925aac1/pathspec-1.1.1.tar.gz"
    sha256 "17db5ecd524104a120e173814c90367a96a98d07c45b2e10c2f3919fff91bf5a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "robotframework" do
    url "https://files.pythonhosted.org/packages/99/82/c7e3f8acb173c63e17cbdffdadf95a55520c0139cc548ce9ac963424361b/robotframework-7.5.1.tar.gz"
    sha256 "00f63dc7b0477a137f8a9c1f2e14db8084a4d187a76f3fec6c2567875c32b932"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/0e/4e/d076a521b10ef43deaaeb1ad9a8e43e426bfe5d1afe7d9034d2803ee647d/typer-0.35.0.tar.gz"
    sha256 "05d30e1894cb77b5df7f29c62daa427e9135d4e926e836eac1a50fca8cb915d1"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    # The `robocop-mcp` server needs the optional `mcp` extra, which is not installed.
    (bin/"robocop-mcp").unlink

    generate_completions_from_executable(bin/"robocop", shell_parameter_format: :typer)
  end

  test do
    (testpath/"brew.robot").write <<~EOT
      *** Test Cases ***
      Homebrew Test
          [Documentation]  Test case in Homebrew formula
          Log  Hello from Homebrew!
    EOT
    assert_match "Missing documentation in suite",
      shell_output("#{bin}/robocop check #{testpath}/brew.robot", 1)
    assert_match "1 file would be reformatted",
      shell_output("#{bin}/robocop format --check #{testpath}/brew.robot", 1)
  end
end
