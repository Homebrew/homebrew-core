class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/f2/00/b1b9661c006976e88b393032a6b6e8a21ec564222eefb7cf8b875fc63c28/nuitka-4.4.4.tar.gz"
  sha256 "9bd3f93943d96f2688a25a23879560c4aa0b95c9c4b8033f88f718669273c4e5"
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
