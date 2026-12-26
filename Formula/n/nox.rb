class Nox < Formula
  include Language::Python::Virtualenv

  desc "Flexible test automation for Python"
  homepage "https://nox.thea.codes/"
  url "https://files.pythonhosted.org/packages/ef/62/3eab5d50998d9b5be6991538c93d7ab16c58555ce750dfb49f4b10302373/nox-2026.12.24.tar.gz"
  sha256 "814d2dd34c989368ceceaf27d08674e341dbbc5bfdc0835a8b782e51692749ef"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4b1aa58d94fe60bc02feb6b63a774576e224a6a95c73f5e869add5c6875fab99"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a795290838962b2a95496985d7faa9f1f341f1963820317cede7323903465835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a795290838962b2a95496985d7faa9f1f341f1963820317cede7323903465835"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a795290838962b2a95496985d7faa9f1f341f1963820317cede7323903465835"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e49d5bcfa5a2014359448530e432d376241c1e700e34c1652d63f69dc2ca4fe1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e49d5bcfa5a2014359448530e432d376241c1e700e34c1652d63f69dc2ca4fe1"
  end

  depends_on "certifi" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: "certifi"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "colorlog" do
    url "https://files.pythonhosted.org/packages/8c/55/ba79756cb90c8d69d599d57785398ac87bba7b19c80e87f4e8a562197c93/colorlog-6.12.0.tar.gz"
    sha256 "2a7924c1dadf18b22a0eb8b06d1c7b01d5341707ec1641eb6fcc4fde0c3e8e5f"
  end

  resource "dependency-groups" do
    url "https://files.pythonhosted.org/packages/b5/16/65e61d8e837e0d70a99a0d4dd76e2af53357c3a03ed1db8ad9b5786d7f25/dependency_groups-1.3.2.tar.gz"
    sha256 "c81831f43828dbc3987ee247eb198241a0152b8e7ceab10977cc3808eb388ac7"
  end

  resource "distlib" do
    url "https://files.pythonhosted.org/packages/45/30/f92307340139a1313826cf048b116353d3d188b2df690f4c67cfbcfd23e2/distlib-0.4.5.tar.gz"
    sha256 "0e40821787eb8831fad1a5a240bc1492f4b206dac47b2f6307576109a6539020"
  end

  resource "filelock" do
    url "https://files.pythonhosted.org/packages/fd/31/6a97257d2f6c287adae314ac5cdaf20fd89d700497daacbb16b9fa415b73/filelock-4.7.0.tar.gz"
    sha256 "e8bd243a446fc6d5b72beaf66ea9c8fe861b9c9282cd22866c41e9899182c076"
  end

  resource "humanize" do
    url "https://files.pythonhosted.org/packages/d0/a7/5391f6db94bf16289ca63ce2632eef2eba7b9991e701016ac66f04539d47/humanize-4.17.0.tar.gz"
    sha256 "1d6a36c453dbfbb3f0b34601d2e0b4ce5d48d780305cd45714843f0068fde6ac"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "python-discovery" do
    url "https://files.pythonhosted.org/packages/f2/a7/fd55dee5ed8ba34c112bb3a166e75ff20a1176781bd32af3d412bd92e7d6/python_discovery-1.9.16.tar.gz"
    sha256 "e47994a5ee081f7e59bd697f239a786720db74728989c6c5c42ffa17d145712f"
  end

  resource "virtualenv" do
    url "https://files.pythonhosted.org/packages/d8/fe/7ffc0db3b7c8b7e0dcfbfd5e4299022eaf6d49dcb826fd7fb3e614bce2ba/virtualenv-21.19.0.tar.gz"
    sha256 "123b198e16bd4700b02c01513d1c3c4e97fb0efb19cdb76c434bb1a3585e9d05"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    (bin/"tox-to-nox").unlink

    generate_completions_from_executable(libexec/"bin/register-python-argcomplete", "nox",
                                         shell_parameter_format: :arg)
  end

  test do
    ENV["LC_ALL"] = "en_US.UTF-8"
    (testpath/"noxfile.py").write <<~PYTHON
      import nox

      @nox.session
      def tests(session):
          session.install("pytest")
          session.run("pytest")
    PYTHON
    (testpath/"test_trivial.py").write <<~PYTHON
      def test_trivial():
          assert True
    PYTHON
    assert_match "usage", shell_output("#{bin}/nox --help")
    assert_match "Sessions defined in #{testpath}/noxfile.py", shell_output("#{bin}/nox --list-sessions")
  end
end
