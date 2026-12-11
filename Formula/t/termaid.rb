class Termaid < Formula
  include Language::Python::Virtualenv

  desc "Render Mermaid diagrams in the terminal"
  homepage "https://github.com/fasouto/termaid"
  url "https://files.pythonhosted.org/packages/e2/1f/1fef711bd5a25f8e7e2471f9f695b03d43eb639346c548f4083cf5db212f/termaid-0.15.0.tar.gz"
  sha256 "0b32934685d841e5e2009dcf373636a8f4dc07ae6f4cf374acec321b89e9c7ca"
  license "MIT"

  bottle do
    manifest_sha256 "39481ace2ac337a5fc1b99c5b52a1f32ca1ee894d0e81f0ea19a901eda48cd7d"
    sha256 cellar: :any_skip_relocation, all: "5985caaf786bfc1c86b74698692f0cab6cd3fcda90da09966ed7ffa59da0711d"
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
