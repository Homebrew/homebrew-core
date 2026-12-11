class Pipdeptree < Formula
  include Language::Python::Virtualenv

  desc "CLI to display dependency tree of the installed Python packages"
  homepage "https://github.com/tox-dev/pipdeptree"
  url "https://files.pythonhosted.org/packages/1c/a0/2a7ce6d8f41a5864abdf7893e553ce61beda3975fa6271d58eff846d1a62/pipdeptree-4.2.19.tar.gz"
  sha256 "fe4b215cc188dfb67730ed6d07400153ce28449989fdd58beb29cbb29cfddc32"
  license "MIT"

  bottle do
    manifest_sha256 "8c8424c987d4620d2f4c81d1f1921a23cada13840564ae0b32480f837b65610c"
    sha256 cellar: :any, arm64_golden_gate: "cfa14b25dc2f4737d877e2b4914248faa178327ad3c0dac551c6c4bf6efdc0bc"
    sha256 cellar: :any, arm64_tahoe:       "838fa0ce5c46eab54faa1860a66f22bdfb9ad9097c4b130c0f99d1331f1cf0e3"
    sha256 cellar: :any, arm64_sequoia:     "06d9ec97e9ffbeab8358df53d8ffff35ab1fff788434966d3c99eee5db0c3cf1"
    sha256 cellar: :any, arm64_linux:       "cc6615cf37d219aba553ccf06108fd2d314910096f6199d692e63838cdd3d19d"
    sha256 cellar: :any, x86_64_linux:      "04e8de291d55f49c63e31c3a5572f61d6952b39d495067863b89c943c267a315"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "rust" => :build
  depends_on "python@3.15"

  pypi_packages exclude_packages: "meson",
                extra_packages:   ["meson-python", "python-sbom"]

  resource "build" do
    url "https://files.pythonhosted.org/packages/bd/67/4898a44ea4f3f8e213b0954ec0aa0a16971d62a6212d6ea3931e97115b99/build-1.6.1.tar.gz"
    sha256 "51cc11666391ab6f092070437ac747002ff46f3e4113a3622177ee6b488bfc53"
  end

  resource "installer" do
    url "https://files.pythonhosted.org/packages/56/d3/2fab33d15004d41ae8e7b5d3e310510f7f34a7e1dd032a3e60d8b38d8fba/installer-1.1.0.tar.gz"
    sha256 "5adc0c01ce62d809989e246987cd68944fe5df8af562d0358f65b2ab15cb5de7"
  end

  resource "meson-python" do
    url "https://files.pythonhosted.org/packages/b4/40/343ae23722d5d66a7b94b752d1b194202640995296379333b274b1860871/meson_python-0.22.1.tar.gz"
    sha256 "52c88628b0e5671592dc2306613fb5f6f3615fd24def059b9894f143b7f9a139"
  end

  resource "nab" do
    url "https://files.pythonhosted.org/packages/9a/af/8ca2139a24ff3d3d10fead0da4f08817deeb4242a9eff8b4fe87b830d73b/nab-0.0.32.tar.gz"
    sha256 "85f1c6fce731ff60df8ff86db5df9433eefd673387db1414ec6a8d8679efda22"
  end

  resource "nab-index" do
    url "https://files.pythonhosted.org/packages/ea/8c/1f4f2822c2233e85656993f00233a931a8b6891f77a3bd8cf1ff04af41fd/nab_index-0.0.32.tar.gz"
    sha256 "a20f2fb84f21f933e36701f0df393f14372be1be9d86358a1c982b8ae2f6706d"
  end

  resource "nab-markersets" do
    url "https://files.pythonhosted.org/packages/cd/01/3ce31549e839f4a69ed4cf61de234a87f6aa5b74f74955f6b0d6157adfdd/nab_markersets-0.0.32.tar.gz"
    sha256 "fa4f096bba17eb9f7db37cadc0ded15a90b3029f96bab4c1e31927acc6e3d8f3"
  end

  resource "nab-project" do
    url "https://files.pythonhosted.org/packages/88/f4/fbb4106f699e466be48af2d8dfe49fdc795ef8acc408c40d1ab86a47f272/nab_project-0.0.32.tar.gz"
    sha256 "9f00e1b5da6d5e74c789c5e7e7d85a87d66f8376ade5ff730a491178af998a4b"
  end

  resource "nab-provider" do
    url "https://files.pythonhosted.org/packages/59/3f/a3e18802bf86ff0381fb3ba52651cf0599dc3d21d3645eff77e06f654f59/nab_provider-0.0.32.tar.gz"
    sha256 "c232721133b7ed5d6a38479da7b4de7b127a26ef88ae1e7806bcc2c44eae3b37"
  end

  resource "nab-resolver" do
    url "https://files.pythonhosted.org/packages/e2/a8/5d0f875c9de58fec5932c35251378de9b37bbca8c7f22e3a55f0d8188a8d/nab_resolver-0.0.32.tar.gz"
    sha256 "9384c343a456ab4ff19762f1d7c012c99dbf9c37be9e56493f871cfe5b30910a"
  end

  resource "packageurl-python" do
    url "https://files.pythonhosted.org/packages/f5/d6/3b5a4e3cfaef7a53869a26ceb034d1ff5e5c27c814ce77260a96d50ab7bb/packageurl_python-0.17.6.tar.gz"
    sha256 "1252ce3a102372ca6f86eb968e16f9014c4ba511c5c37d95a7f023e2ca6e5c25"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pyproject-hooks" do
    url "https://files.pythonhosted.org/packages/6d/5d/f2ddeef4a855a102aaae5e97826a0260007522ab504421b75addfdb1517c/pyproject_hooks-1.3.3.tar.gz"
    sha256 "defda19b854fa0d3bd4f76ea4ddcba8abd7dcfcdd585a6690ade050744fc5f43"
  end

  resource "pyproject-metadata" do
    url "https://files.pythonhosted.org/packages/4f/76/1cae539918a7b1746d624c2f01560b793c22cd8c081157505bb9bbf0e34d/pyproject_metadata-0.12.1.tar.gz"
    sha256 "8809a4df6fe08279b39a8890669506ed3158e0617855ac9aff098fcbe772ae4c"
  end

  resource "python-sbom" do
    url "https://files.pythonhosted.org/packages/eb/2a/c65b33d002f4cb910afbe3a9cae6fb12cdf348fe62fe48c2b746401b079f/python_sbom-0.5.0.tar.gz"
    sha256 "fc7b2c46fa40f52e587ac59cada775e83dcac231fafa90b7a71c3554527ddfb6"
  end

  resource "tomli" do
    url "https://files.pythonhosted.org/packages/b0/78/9ad63712633ed3ab5cc1a648d863d7e7da371e9425e209555a0fe711b695/tomli-2.5.0.tar.gz"
    sha256 "264507556cd8b8c8e7c6ee037cdf443a463f03f4c958e57195e3d369711b8ff6"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "zipremove" do
    url "https://files.pythonhosted.org/packages/92/30/47d65b9213f52df8a51f603cb0a2e5ef02c22172a8a17805e46c3beabb0d/zipremove-0.10.0.tar.gz"
    sha256 "3c5957c115447b54299d3a23128764b59c4558fc98c4b878ff2dbc5db8a62021"
  end

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources.reject { |r| r.name == "meson-python" }
    # meson-python self-hosts via backend-path; without isolation it uses brew meson and ninja
    venv.pip_install resource("meson-python"), build_isolation: false
    venv.pip_install_and_link buildpath, build_isolation: false
  end

  test do
    assert_match "pipdeptree==#{version}", shell_output("#{bin}/pipdeptree --all")

    assert_empty shell_output("#{bin}/pipdeptree --user-only").strip

    assert_equal version.to_s, shell_output("#{bin}/pipdeptree --version").strip
  end
end
