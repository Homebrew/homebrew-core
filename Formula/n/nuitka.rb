class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/61/1a/7c010283ba2ccfd37bcb2f5bd7b8efb1154af26e76bbf7d54458dccaaafd/nuitka-4.4.2.tar.gz"
  sha256 "7abbdc0c97acafaa6ae6aa5c3342edb362b72247565c1c965c347a42cc222361"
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
