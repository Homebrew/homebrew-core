class Autopep8 < Formula
  include Language::Python::Virtualenv

  desc "Automatically formats Python code to conform to the PEP 8 style guide"
  homepage "https://github.com/hhatto/autopep8"
  url "https://files.pythonhosted.org/packages/0f/14/c3db2b8de253ec5e212cc466e9fce956bc03cad897912379bdf211970557/autopep8-2.4.0.tar.gz"
  sha256 "d0ee920c349939c0e8b4df38ac78dd61443d918cf6156d4da0815f9e0e702210"
  license "MIT"

  bottle do
    manifest_sha256 "dd7f1f2afec4ea21818d6403b6160f24eef6c5f21027c2e209075e0e00ab69d7"
    sha256 cellar: :any_skip_relocation, all: "1fb9380a886d46945ccd3f48687c40ea97b3f44ef682210de85d221194e1485e"
  end

  depends_on "python@3.15"

  resource "pycodestyle" do
    url "https://files.pythonhosted.org/packages/86/df/178e41c9ed0ff33c23b3f3757e4e658c889f9abc5ad76ece6cd607b12e9c/pycodestyle-2.15.0.tar.gz"
    sha256 "318f5db083869b4c4dad922d0b11124fb27ab181b6730b93371da671e31bd50e"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    output = pipe_output("#{bin}/autopep8 -", "x='homebrew'", 0)
    assert_equal "x = 'homebrew'", output.strip
  end
end
