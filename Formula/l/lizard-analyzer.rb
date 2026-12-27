class LizardAnalyzer < Formula
  include Language::Python::Virtualenv

  desc "Extensible Cyclomatic Complexity Analyzer"
  homepage "https://github.com/terryyin/lizard"
  url "https://files.pythonhosted.org/packages/eb/b8/6ec0dedb2db677b7457d6503b57883da1056f79714e4c36822053c147f5c/lizard-1.26.2.tar.gz"
  sha256 "1ad9ea298b72957748e9bd866acabbe96a39341f16b60f3bcba71d8269777cc7"
  license "MIT"

  bottle do
    manifest_sha256 "de943c212c538e99f3f399d697c57aa58c6a0ba032b44e2eab6b83645d02839b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "47b36b848d6a58df9407651927299dc644586ed2edf860bd513b1f7ae0b83da8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b28db89180f8c454521320b262801861418a26ec220a7c2673fa9e36a5b8fc62"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "117d9f4a69a05e409e4311ef63ff37165f63e5055cf28080aec7e352370cc6ec"
    sha256 cellar: :any,                 arm64_linux:       "8b0c364e24a23685f35d157687159d4813177a00238d844db9bb5a37598f7a1a"
    sha256 cellar: :any,                 x86_64_linux:      "c380abf944146d0dff636d0f24411fc458de8b323505e491afd29ee8e7c5773e"
  end

  depends_on "python@3.15"

  conflicts_with "lizard", because: "both install `lizard` binaries"

  pypi_packages extra_packages: "jinja2"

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

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"test.swift").write <<~SWIFT
      let base = 2
      let exponent_inner = 3
      let exponent_outer = 4
      var answer = 1

      for _ in 1...exponent_outer {
        for _ in 1...exponent_inner {
          answer *= base
        }
      }
    SWIFT

    output = shell_output("#{bin}/lizard --languages swift #{testpath}/test.swift")
    assert_match "1 file analyzed.", output
    html_output = shell_output("#{bin}/lizard --html --languages swift #{testpath}/test.swift")
    assert_match "<!DOCTYPE HTML PUBLIC", html_output
  end
end
