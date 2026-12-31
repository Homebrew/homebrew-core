class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/fc/62/5798949a1cc29496153db5e978233684dd92423420006fb4cd2c2da9f492/nuitka-4.5.tar.gz"
  sha256 "b4c5c72fb3ab225d206882e8eb4daebe851e301a95b0d0762a8e0b39959e9c1e"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "6c119146c2075e09a783f71b439f2f2353478828e708f64078e7a1670aac70dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41de4f77747cae403e01f74ec13111fc9a9ca45e83e6257f5be796ef49d3c79c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ab1b70a4b55acb093c6b217204db25189edfd235fc0fd46efb91c3e707287de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cf52501f4259e808624cf9063042ae4546f156d223a86a675cac28106f5bde0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea139fea5463564b1db9026e89293034c00538043a5ee975421fea6d3ad319af"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "381a0ff7d020bf1f935ed873c43b7549a58990d0608b1d0c2f34b50c2fbada20"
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
