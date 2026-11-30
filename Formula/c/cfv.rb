class Cfv < Formula
  include Language::Python::Virtualenv

  desc "Test and create various files (e.g., .sfv, .csv, .crc., .torrent)"
  homepage "https://github.com/cfv-project/cfv"
  url "https://files.pythonhosted.org/packages/90/e2/4982f414f04c47c5344739ecc6dfd70fe75139d0672e0b080929aea309f9/cfv-3.2.0.tar.gz"
  sha256 "090d453fc9beeb9cf37ae8edf7ebae3d9686ac9382d4bea5df9191b429e6403c"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "b1fc384fea4556f46ad152928c7a0ac02b676795997cde5f7c8dbf88e0320072"
    sha256 cellar: :any_skip_relocation, all: "c01efc6fe29098ab67692bd739036cb8b02f948fe72a37503dd989dd10c2c8ae"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install_and_link(buildpath, build_isolation: false)
  end

  test do
    (testpath/"test/test.txt").write "Homebrew!"

    cd "test" do
      assert_match version.to_s, shell_output("#{bin}/cfv --version")

      system bin/"cfv", "-t", "sha1", "-C", "test.txt"
      assert_path_exists Pathname.pwd/"test.sha1"
      assert_match "9afe8b4d99fb2dd5f6b7b3e548b43a038dc3dc38", File.read("test.sha1")
    end
  end
end
