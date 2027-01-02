class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/a1/a8/d666f76d6037d3078dc7aabf921fd1df6ae88011c414168a005700cc906a/nuitka-4.5.1.tar.gz"
  sha256 "f8afc18fa822a3dc61b9775b9869dd874b123f7d1939d39bd5606034d13290e4"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "41e5b1376c9d8299e54cca58e8315b776dbfff9b67f9d5f6f455a212aef1344c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92d530ebbe9fd8a3c2230bca716dcec0a2307e8c9a15dcda247b52f474512af6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f2248e4de1c1382c2b7545a6ebddc57591f9656dbba7142a87eecb92d63ac4a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bcb04a8d5560743e7607c96a66c1fe5ac06e14708894a29340138745d6b05c89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2701daebafde860453a3d7e9cc9095b3cff172b8e4292e09e8965f3f80265726"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3d66a4a7e9ce0d25d17a9c3f1b158c7eba255561f35a364d22a1e1c70286f307"
  end

  depends_on "ccache"
  depends_on "python@3.15"

  on_linux do
    depends_on "patchelf"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    man1.install buildpath.glob("doc/*.1")
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      def talk(message):
          return "Talk " + message

      def main():
          print(talk("Hello World"))

      if __name__ == "__main__":
          main()
    PYTHON
    assert_match "Talk Hello World", shell_output("#{libexec}/bin/python test.py")
    system bin/"nuitka", "--onefile", "-o", "test", "test.py"
    assert_match "Talk Hello World", shell_output("./test")
  end
end
