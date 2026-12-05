class Dtrx < Formula
  include Language::Python::Virtualenv

  desc "Intelligent archive extraction"
  homepage "https://pypi.org/project/dtrx/"
  url "https://files.pythonhosted.org/packages/12/c2/e678320a0051cbbe5de91d1836998bac858086852a135441d7d0bfddc1c1/dtrx-8.7.1.tar.gz"
  sha256 "d3be625ce7860c82d5159a551bbd215eada8a11cf4f82557e4f77eabc0986e43"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    rebuild 2
    manifest_sha256 "f44d0752c047ddb7d4bc8cbf576e1b99d42930af2367101b125c1b974c2e9b47"
    sha256 cellar: :any_skip_relocation, all: "9050efb57c6ea74b220018fd17370eb79b938a50ad99300846e9d150e83bd5b5"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"
  # Include a few common decompression handlers
  depends_on "sevenzip"
  depends_on "xz"

  uses_from_macos "zip" => :test
  uses_from_macos "bzip2"
  uses_from_macos "unzip"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install_and_link(buildpath, build_isolation: false)
  end

  # Test a simple unzip. Sample taken from unzip formula
  test do
    (testpath/"test1").write "Hello!"
    (testpath/"test2").write "Bonjour!"
    (testpath/"test3").write "Hej!"

    system "zip", "test.zip", "test1", "test2", "test3"
    %w[test1 test2 test3].each do |f|
      rm f
      refute_path_exists testpath/f, "Text files should have been removed!"
    end

    system bin/"dtrx", "--flat", "test.zip"

    %w[test1 test2 test3].each do |f|
      assert_path_exists testpath/f, "Failure unzipping test.zip!"
    end

    assert_equal "Hello!", (testpath/"test1").read
    assert_equal "Bonjour!", (testpath/"test2").read
    assert_equal "Hej!", (testpath/"test3").read
  end
end
