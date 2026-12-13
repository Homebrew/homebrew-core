class Termaid < Formula
  include Language::Python::Virtualenv

  desc "Render Mermaid diagrams in the terminal"
  homepage "https://github.com/fasouto/termaid"
  url "https://files.pythonhosted.org/packages/61/ca/88239187a49a0795db44ebd0e996d45c1dd80204f079daf9d09e2a724f0f/termaid-0.16.0.tar.gz"
  sha256 "511f7b7340bb8e0d962a80792854d6e6467cdfd2597da57d9b69e8430f290738"
  license "MIT"

  bottle do
    manifest_sha256 "efbdffbd0e8f283fe8be65fd0a09c034e4a3d118466d7e16cdb17f179ce18aaa"
    sha256 cellar: :any_skip_relocation, all: "b308b31dcc61fb8c69de9895b64cdcc9fe6e1d9c3aebcc07fc414a620c4d1b22"
  end

  depends_on "python@3.15"

  allow_network_access! :build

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
