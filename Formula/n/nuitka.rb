class Nuitka < Formula
  include Language::Python::Virtualenv

  desc "Python compiler written in Python"
  homepage "https://nuitka.net"
  url "https://files.pythonhosted.org/packages/a1/a8/d666f76d6037d3078dc7aabf921fd1df6ae88011c414168a005700cc906a/nuitka-4.5.1.tar.gz"
  sha256 "f8afc18fa822a3dc61b9775b9869dd874b123f7d1939d39bd5606034d13290e4"
  license "AGPL-3.0-only"
  head "https://github.com/Nuitka/Nuitka.git", branch: "develop"

  bottle do
    manifest_sha256 "609a2ee9d3ef3ba8ff84bebe05c47fc43567f12ad2d065200f258a692cd5ba52"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "096e56181b7f7f2fad2ba01474655a4099c0d2a9f2c80c3508a8ec3c5bc48f6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "52a01eba7db7ade561def9a628b2aa75936d15d7b3babcdbe9377ad9fcd54ecd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3daed29d62ea5184e0534ec6a2817f75e5b0513cd8d7496637016aa4ed5cf305"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a61218ffab40719f8ed647780e24676adfae959e2146f417fc66db51aa4062e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3f167a2370336ca47e5b94598541a1456b4d067641965f8bd3a6b5209b1e710c"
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
