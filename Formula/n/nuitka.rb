class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/98/10/23da3bb108ddadd64dca0f6d8f5ddf2a483f1bb2804aff45d1ff6bcbb9f3/nuitka-4.4.3.tar.gz"
  sha256 "e6fbbd2890b697befcc974d8afbd699d0e5d25c1960cd8a7461a0297fdaa6950"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "50659b060266bc44984779fd7bda0e644856ebdf477933a695489b61b58c0e82"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef4095e3f52f96dc34242264dab3e1adb55d1b5ba8b61533689be48d960018e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "71aeb732233379d3a44a3b1ee304f7b4789150ff226df06a95fa13cc69a527bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aefad6aef3ac864adf5d50588e391d1f4e69461d1da38acc74de74ba1b126087"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7878b3ba0dbff64adc7453a36095919e6fd04913c61272190085c61e0e98d1ea"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7f418d3c0c4bc6f009adc106cba07748e01259b54d113c2456162d7af9f00a63"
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
