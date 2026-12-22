class PythonSbom < Formula
  include Language::Python::Virtualenv

  desc "SBOMs for Python distributions: write PEP 770 CycloneDX SBOMs into wheels"
  homepage "https://python-sbom.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/a8/31/70b97fdb048047f113280272c655676285e70c62f3af78389af32c515c07/python_sbom-0.7.1.tar.gz"
  sha256 "8bd026d6f6b15d6c00d7ae8ff853aec50981496e1fb73a171c0f3ec7c29fda95"
  license "MIT"
  head "https://github.com/tox-dev/python-sbom.git", branch: "main"

  bottle do
    manifest_sha256 "b59604d964fd4d3eb391295a72ebb854b13046abb2aa738454594ec8dcd4794f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2809d7dcf249e6ec9be28e7a09aa0f34938ecc6264ba65260fae4bb7cf8a1ec9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2809d7dcf249e6ec9be28e7a09aa0f34938ecc6264ba65260fae4bb7cf8a1ec9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2809d7dcf249e6ec9be28e7a09aa0f34938ecc6264ba65260fae4bb7cf8a1ec9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "431e75d4862e7e620d6fda8d59558eda6ed7757963a5161f160ba22066c4f8a1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "431e75d4862e7e620d6fda8d59558eda6ed7757963a5161f160ba22066c4f8a1"
  end

  depends_on "python@3.15"

  resource "installer" do
    url "https://files.pythonhosted.org/packages/56/d3/2fab33d15004d41ae8e7b5d3e310510f7f34a7e1dd032a3e60d8b38d8fba/installer-1.1.0.tar.gz"
    sha256 "5adc0c01ce62d809989e246987cd68944fe5df8af562d0358f65b2ab15cb5de7"
  end

  resource "packageurl-python" do
    url "https://files.pythonhosted.org/packages/f5/d6/3b5a4e3cfaef7a53869a26ceb034d1ff5e5c27c814ce77260a96d50ab7bb/packageurl_python-0.17.6.tar.gz"
    sha256 "1252ce3a102372ca6f86eb968e16f9014c4ba511c5c37d95a7f023e2ca6e5c25"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "zipremove" do
    url "https://files.pythonhosted.org/packages/92/30/47d65b9213f52df8a51f603cb0a2e5ef02c22172a8a17805e46c3beabb0d/zipremove-0.10.0.tar.gz"
    sha256 "3c5957c115447b54299d3a23128764b59c4558fc98c4b878ff2dbc5db8a62021"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/python-sbom --version")

    touch testpath/"pyproject.toml"
    system python3, "-c", <<~PYTHON
      import zipfile
      with zipfile.ZipFile("foo-1.0-py3-none-any.whl", "w") as archive:
          archive.writestr("foo-1.0.dist-info/METADATA", "Name: foo\\nVersion: 1.0\\n")
          archive.writestr("foo-1.0.dist-info/RECORD", "")
    PYTHON

    output = shell_output("#{bin}/python-sbom embed foo-1.0-py3-none-any.whl")
    assert_match "wrote foo-1.0.dist-info/sboms/foo.cdx.json", output

    system python3, "-m", "zipfile", "-e", "foo-1.0-py3-none-any.whl", "extracted"
    sbom = testpath/"extracted/foo-1.0.dist-info/sboms/foo.cdx.json"
    assert_equal "pkg:pypi/foo@1.0", JSON.parse(sbom.read)["metadata"]["component"]["purl"]

    system bin/"python-sbom", "spdx", sbom, "foo.spdx.json"
    assert_equal "foo-1.0", JSON.parse((testpath/"foo.spdx.json").read)["name"]
  end
end
