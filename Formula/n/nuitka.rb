class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/98/10/23da3bb108ddadd64dca0f6d8f5ddf2a483f1bb2804aff45d1ff6bcbb9f3/nuitka-4.4.3.tar.gz"
  sha256 "e6fbbd2890b697befcc974d8afbd699d0e5d25c1960cd8a7461a0297fdaa6950"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "2ddbb42bacbbd490a9db550ee5a72230552a97dbc710fffc94d7dbaa2b4808c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bada26cd16f9f535485a3ec02808f98d7a26370434ecefdb8603ef80909258ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac84884188d3e14da7ab6c82c118d207e48a5f56bf60464e2d8d68d20f84ebb9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e7cc009f6b1f07834a6a3142624297f5d0ae02c187427e1b00b56882c3e75ced"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "403b32db2d8e2f5233144abb426ba765fe92786062a248b85ca7ac205bb5a7d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f802ff46ea6b1d85ce198c91923ebc4d160b3ae89558d843a6e3277f8590f168"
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
