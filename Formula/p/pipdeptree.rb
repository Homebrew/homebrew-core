class Pipdeptree < Formula
  include Language::Python::Virtualenv

  desc "CLI to display dependency tree of the installed Python packages"
  homepage "https://github.com/tox-dev/pipdeptree"
  url "https://files.pythonhosted.org/packages/4b/ea/bc62848504a03bbf69d804ea9850d4bc39873842706d0fa30cff3e051eba/pipdeptree-4.2.21.tar.gz"
  sha256 "fc8197b7455f29714b12d7d5a917bab1f4672ae9389f818665c9a3475f67c5d7"
  license "MIT"

  bottle do
    manifest_sha256 "3953d9b03639196bec95022adfac186bc53095c3d8318729ab46d3ac4c37d931"
    sha256 cellar: :any, arm64_golden_gate: "d031497c356c9894fb659f0fc33530702ab2c0605550b4555a3eb9b247c78342"
    sha256 cellar: :any, arm64_tahoe:       "fff7fb58c2e22efb2c3ca487e8115fdd5be1f7113494640a7a4733ef9106bff6"
    sha256 cellar: :any, arm64_sequoia:     "146c13b5c3b604295d30d0e2366c4e01ae06d3b82d26a1e80bf7d65da175ccab"
    sha256 cellar: :any, arm64_linux:       "bfabcb6eb74136558381950d2183169564e3a1e9c7d7181ed0acbc9867493c37"
    sha256 cellar: :any, x86_64_linux:      "28f1d45e36a2537ad771b19f8b8ee4f435630086cdc768a7d3a070a69d93ac19"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "rust" => :build
  depends_on "python@3.15"

  pypi_packages exclude_packages: "meson",
                extra_packages:   ["meson-python", "python-sbom"]

  resource "installer" do
    url "https://files.pythonhosted.org/packages/56/d3/2fab33d15004d41ae8e7b5d3e310510f7f34a7e1dd032a3e60d8b38d8fba/installer-1.1.0.tar.gz"
    sha256 "5adc0c01ce62d809989e246987cd68944fe5df8af562d0358f65b2ab15cb5de7"
  end

  resource "meson-python" do
    url "https://files.pythonhosted.org/packages/b4/40/343ae23722d5d66a7b94b752d1b194202640995296379333b274b1860871/meson_python-0.22.1.tar.gz"
    sha256 "52c88628b0e5671592dc2306613fb5f6f3615fd24def059b9894f143b7f9a139"
  end

  resource "nab" do
    url "https://files.pythonhosted.org/packages/bd/5f/abd979c8d56c4c488ccd4902c9e96bbc96ad604d313da24d503a77900cbc/nab-0.0.33.tar.gz"
    sha256 "80d663c60b5bfcdafa04fb256b4429a16e472b286171b32d88e2d3e04e44aa56"
  end

  resource "nab-candidates" do
    url "https://files.pythonhosted.org/packages/45/44/1b7cb8cea59763d505e236b260eb29d0effa780dd92e67514664a8b8bb03/nab_candidates-0.0.33.tar.gz"
    sha256 "5c0c9fbdca2ced16c181dc143661dafeeb8c26c59f5f1928d7a0076cc085fc29"
  end

  resource "nab-index" do
    url "https://files.pythonhosted.org/packages/aa/82/ac0e698b81a55bb332b87f98a4f5dc12980cf54cf1dc583ecec9dd92b0e9/nab_index-0.0.33.tar.gz"
    sha256 "009b548c897b310f311bd26e407d63b15c3a4fabb45e0fea184efd518fa5b694"
  end

  resource "nab-markersets" do
    url "https://files.pythonhosted.org/packages/2c/67/7ef591a9412ef58474cfec0b254cbcdb8504003828b130dcfbf74eaf58d0/nab_markersets-0.0.33.tar.gz"
    sha256 "130648dccbc5dbafd7834d7260986db078689c24daeb2316e51156d8c08f2968"
  end

  resource "nab-project" do
    url "https://files.pythonhosted.org/packages/43/22/105ed6b257e3df9a6a082559820612de3f3f3b0b223a68cf002b546e5d7f/nab_project-0.0.33.tar.gz"
    sha256 "9e6572a219d246323ff0b0643144f500e0dbd5f45d49f17d7a020348d85fe323"
  end

  resource "nab-provider" do
    url "https://files.pythonhosted.org/packages/91/23/230f263edd41aa86ec082ca64e20f48444652f7c77e8eca090bffb4b4a62/nab_provider-0.0.33.tar.gz"
    sha256 "48d1217f429ebb590a73909d85e8806eae399963f30269e2d34fa7c80af03b7a"
  end

  resource "nab-resolver" do
    url "https://files.pythonhosted.org/packages/13/dd/d81de0ec833339f6d8a08eddd007dbc055827b62df8004e76f742fe58be3/nab_resolver-0.0.33.tar.gz"
    sha256 "8f5e23fed1cfbd6d7ebdefe10ae5a8ce5a58d31a6aa33336f80d66bf16313f1c"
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
