class Gcovr < Formula
  include Language::Python::Virtualenv

  desc "Reports from gcov test coverage program"
  homepage "https://gcovr.com/"
  url "https://files.pythonhosted.org/packages/a5/57/9e3fca15e068b88914ee6d1c55a58159ef939bd478300b82b72d38fae886/gcovr-8.9.tar.gz"
  sha256 "1f9edab3a07ba73ba31dde0c27f816cadb32fa5e7b7bde86ae72f7afdb8eaf00"
  license "BSD-3-Clause"
  head "https://github.com/gcovr/gcovr.git", branch: "main"

  bottle do
    manifest_sha256 "d3065d7e62d407fb24a995724d12872e93c6d81b54044995c5259cd12e2d8a38"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5d26b5cc8e8c212256f4e62e8901ec2fb29061237eb71622c00469d37f4d205"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eebb7be4341730fedeb4366786a5b0cfdfdb2f72dfaf24f679ba41bb8d7152bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75c640b02eac8b2fcf1b642e7c8b236c6dead98df6b6e87d9ff5ac0fea9600eb"
    sha256 cellar: :any,                 arm64_linux:       "2c179fe802b67f28c61702aa2b628948bbfa331464cd41124c201a007d012d8a"
    sha256 cellar: :any,                 x86_64_linux:      "f8462b5d6e8ff8ebb17eac834cb74840fc66f69f14e35a1d5e8955386a4a10d2"
  end

  depends_on "python@3.15"

  uses_from_macos "libxml2", since: :ventura
  uses_from_macos "libxslt"

  resource "colorlog" do
    url "https://files.pythonhosted.org/packages/8c/55/ba79756cb90c8d69d599d57785398ac87bba7b19c80e87f4e8a562197c93/colorlog-6.12.0.tar.gz"
    sha256 "2a7924c1dadf18b22a0eb8b06d1c7b01d5341707ec1641eb6fcc4fde0c3e8e5f"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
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
    (testpath/"example.c").write <<~C
      int main() {
        return 0;
      }
    C

    # gcov must match the c compiler version, which is gcc-12 on linux
    ENV["GCOV"] = ENV.cc.sub("gcc", "gcov") if OS.linux?
    system ENV.cc, "--coverage", "-g", "-O0", "-o", "example", "example.c"
    assert_match "Code Coverage Report", shell_output("#{bin}/gcovr")
  end
end
