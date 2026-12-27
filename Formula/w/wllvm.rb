class Wllvm < Formula
  include Language::Python::Virtualenv

  desc "Toolkit for building whole-program LLVM bitcode files"
  homepage "https://pypi.org/project/wllvm/"
  url "https://files.pythonhosted.org/packages/4b/df/31d7519052bc21d0e9771e9a6540d6310bfb13bae7dacde060d8f647b8d3/wllvm-1.3.1.tar.gz"
  sha256 "3e057a575f05c9ecc8669a8c4046f2bfdf0c69533b87b4fbfcabe0df230cc331"
  license "MIT"
  revision 1
  compatibility_version 1

  bottle do
    rebuild 7
    manifest_sha256 "bc71a31c1c96b5ae045ac76227bed3b60062a643f05266482d4c7e95f4ae8225"
    sha256 cellar: :any_skip_relocation, all: "e0626150b6fa122d1618d8685fb547a6fc094d6a2bb65295cf0244f4b8e761ce"
  end

  depends_on "python-setuptools" => :build
  depends_on "llvm" => :test
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install_and_link(buildpath, build_isolation: false)
  end

  test do
    ENV.prepend_path "PATH", formula_opt_bin("llvm")
    (testpath/"test.c").write "int main() { return 0; }"

    with_env(LLVM_COMPILER: "clang") do
      system bin/"wllvm", testpath/"test.c", "-o", testpath/"test"
    end
    assert_path_exists testpath/".test.o"
    assert_path_exists testpath/".test.o.bc"

    system bin/"extract-bc", testpath/"test"
    assert_path_exists testpath/"test.bc"
  end
end
