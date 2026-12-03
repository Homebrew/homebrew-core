class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/38/52/f88a5b22183c26483ea6853971531e2576794a889aa6283faf4c75f89b33/nuitka-4.4.1.tar.gz"
  sha256 "217fe3dcf4c9a7a946286c48a3e539517674298af8d42975b47576b3adedbf17"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "75bca11f41fe791a3f8e1f823c70a87366ec1c60eb618c0f6ee9d7ce25db2a54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51061fbe8b637e6bfb0ced655693230753cbee855cb08a1138cff982860ae846"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e54b99b0990bb8a5e7e52bd478e5a50278762e749cc7b38b21611d7723e379c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "924a2debe7979a0910f53710320b191e99bbe966ed343250be3eddce8cb46fd6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47b3a4a17492746081849d399ccc7f923d67c6912fa18f989b7eb04838a62467"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d015bf8f9453a8e229a480532cdec4090b07d728b80b94821f51595d9a04fd96"
  end

  depends_on "ccache"
  depends_on "python@3.15"

  on_linux do
    depends_on "patchelf"
  end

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
