class Termaid < Formula
  include Language::Python::Virtualenv

  desc "Render Mermaid diagrams in the terminal"
  homepage "https://github.com/fasouto/termaid"
  url "https://files.pythonhosted.org/packages/61/ca/88239187a49a0795db44ebd0e996d45c1dd80204f079daf9d09e2a724f0f/termaid-0.16.0.tar.gz"
  sha256 "511f7b7340bb8e0d962a80792854d6e6467cdfd2597da57d9b69e8430f290738"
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
