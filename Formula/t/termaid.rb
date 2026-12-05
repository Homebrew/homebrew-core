class Termaid < Formula
  include Language::Python::Virtualenv

  desc "Render Mermaid diagrams in the terminal"
  homepage "https://github.com/fasouto/termaid"
  url "https://files.pythonhosted.org/packages/e2/1f/1fef711bd5a25f8e7e2471f9f695b03d43eb639346c548f4083cf5db212f/termaid-0.15.0.tar.gz"
  sha256 "0b32934685d841e5e2009dcf373636a8f4dc07ae6f4cf374acec321b89e9c7ca"
  license "MIT"

  bottle do
    manifest_sha256 "3625ebfeec5a4553c6d5054370597a106dcf62206ea6c81ba391a68fc6fa37ad"
    sha256 cellar: :any_skip_relocation, all: "83392319bfea46ef1ddacb8fd1e2448ac94c09074a2bdbbe016dfd887032d782"
  end

  depends_on "python@3.15"

  def install
    virtualenv_install_with_resources
  end

  test do
    output = pipe_output(bin/"termaid", "graph LR\n  A[Start] --> B[End]\n")
    assert_match "Start", output
    assert_match "End", output
    assert_match version.to_s, shell_output("#{bin}/termaid --version")
  end
end
