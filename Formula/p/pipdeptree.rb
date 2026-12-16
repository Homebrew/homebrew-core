class Pipdeptree < Formula
  include Language::Python::Virtualenv

  desc "CLI to display dependency tree of the installed Python packages"
  homepage "https://github.com/tox-dev/pipdeptree"
  url "https://files.pythonhosted.org/packages/ac/47/fd52e6782e328ab577d434cfe240e5619f0dc38e33d388432c88aeaf844d/pipdeptree-4.2.23.tar.gz"
  sha256 "a201a27c3f9e763b68a5b7f6875747c95183fdca4d0d14fc4cdf61067993270c"
  license "MIT"

  bottle do
    manifest_sha256 "5f9d2336ad6286e7b2a28f6f9acc3a39bd6253139d01f6dd13523652f90be645"
    sha256 cellar: :any, arm64_golden_gate: "4dbe38555c40718ee805985a770d55218c37ddda1e83d3fc3808471b6a7903f0"
    sha256 cellar: :any, arm64_tahoe:       "c5782911629fd94ea89787f5b435c1a6678412aabb7f2005990c9dfb8c4a8c61"
    sha256 cellar: :any, arm64_sequoia:     "d333b49f84b06aaa8624a64c5e12aae952d8d3e621c1a6a83cba1215d1af4e58"
    sha256 cellar: :any, arm64_linux:       "120e541a26c4bb93c329c2d40450b17d7219527c8606d45eddb8b0a265aa5c0b"
    sha256 cellar: :any, x86_64_linux:      "9cbe711cd659890ba37371f25b5e157e5944efb558acd7bcaafd90d8f25d7828"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "rust" => :build
  depends_on "python@3.15"

  pypi_packages exclude_packages: "meson",
                extra_packages:   ["meson-python", "python-sbom", "python-sbom-backend"]

  resource "installer" do
    url "https://files.pythonhosted.org/packages/56/d3/2fab33d15004d41ae8e7b5d3e310510f7f34a7e1dd032a3e60d8b38d8fba/installer-1.1.0.tar.gz"
    sha256 "5adc0c01ce62d809989e246987cd68944fe5df8af562d0358f65b2ab15cb5de7"
  end

  resource "meson-python" do
    url "https://files.pythonhosted.org/packages/b4/40/343ae23722d5d66a7b94b752d1b194202640995296379333b274b1860871/meson_python-0.22.1.tar.gz"
    sha256 "52c88628b0e5671592dc2306613fb5f6f3615fd24def059b9894f143b7f9a139"
  end

  resource "nab" do
    url "https://files.pythonhosted.org/packages/06/7f/5470aace812e9bc746801a73bf55e7ec6c626f054e4b816972bb8a47111d/nab-0.0.34.tar.gz"
    sha256 "c46dd39cd85d687dfe7460f44d00957000a1831e70b638272e5fbbd6ae03193f"
  end

  resource "nab-candidates" do
    url "https://files.pythonhosted.org/packages/c7/5d/e2c37324373e6bcf6b79dbc0ccf2485c1130d610b5e778a07749302682f5/nab_candidates-0.0.34.tar.gz"
    sha256 "afc3834979e187b3f1737afd61b2c94c955b4ce71cfdd86fbc0c4a3bb131d1cc"
  end

  resource "nab-index" do
    url "https://files.pythonhosted.org/packages/66/36/c3fbf1a626ff44f271a5430cee0e4ba3a291213557e5acfbd093632c2e55/nab_index-0.0.34.tar.gz"
    sha256 "89b6e470b2b91045f4dc996ab9ba4d57137ce40d012a915952bf335f2ebdac38"
  end

  resource "nab-markersets" do
    url "https://files.pythonhosted.org/packages/ce/d8/dcf79b44cc1ef232d1d075bb4efdd8792e660420e2cb433e4bc2f3cf205c/nab_markersets-0.0.34.tar.gz"
    sha256 "1eca361c2c360fdf657cf4231358e4b4288dfbb8b0a957c1bd7bfd239581bf86"
  end

  resource "nab-project" do
    url "https://files.pythonhosted.org/packages/ff/6b/9e1c8fe1095073c910863f2225a7a6056f2ad68e4126e7854fb86f83a907/nab_project-0.0.34.tar.gz"
    sha256 "5fb3189bb66131968ffb1761e97932b2d17892d6297fd7f2523bf9f123447306"
  end

  resource "nab-provider" do
    url "https://files.pythonhosted.org/packages/c7/41/9b488bb0153212c4333b9d35958ae439f767c7af13cea43ed3aa622f8da9/nab_provider-0.0.34.tar.gz"
    sha256 "95351e7e97e262857155344a9a23c12dd50358071bfea8a6d3e85607181f2295"
  end

  resource "nab-resolver" do
    url "https://files.pythonhosted.org/packages/c2/da/198fc961e1fb5f5f089825e0246cdd003820eddb4e8f04047e15600c01cb/nab_resolver-0.0.34.tar.gz"
    sha256 "37426997dc957a5f290a4380b503be1f2447924475d05671afa813f02a508d26"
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
    url "https://files.pythonhosted.org/packages/d0/c2/50ded9494732353e12beb1a7ad8d6118f489fb4dc2d2c54d1fcad6ca6a30/python_sbom-0.6.0.tar.gz"
    sha256 "421c17401046b3eeafb5b46cdac1ff3b5d56664ea63fb2b0155977fe11c54898"
  end

  resource "python-sbom-backend" do
    url "https://files.pythonhosted.org/packages/26/6c/794735b6d6026328600ac697b27d9a49ac7b7682f01d1169e5b562d3e863/python_sbom_backend-0.1.1.tar.gz"
    sha256 "d25108fe223a90102d039c10712698ce768edda94432db2d1dbf0f4e140bec49"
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

  allow_network_access! :build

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
