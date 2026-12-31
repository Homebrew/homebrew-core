class Pyinvoke < Formula
  include Language::Python::Virtualenv

  desc "Pythonic task management & command execution"
  homepage "https://www.pyinvoke.org/"
  url "https://files.pythonhosted.org/packages/5d/e0/571b6b1a37cc59d0823f08611066d3aeb7a75683aa72626c26ca1f861f34/invoke-3.0.4.tar.gz"
  sha256 "069f7a26d84a1a269979158ed8af142bb57b2ac506e4c07ca9ee6b63bac40206"
  license "BSD-2-Clause"
  head "https://github.com/pyinvoke/invoke.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "0b5abdb1c7bbae0a5e02077680bb38498cfbc52474cb3d30b2b77902059452f6"
    sha256 cellar: :any_skip_relocation, all: "d235da7eec7c59bbed91f9313386cf2bb18bdbec988cda9b229b28f373097974"
  end

  depends_on "python@3.15" # Do not remove runtime dependency https://github.com/Homebrew/homebrew-core/issues/151248

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"tasks.py").write <<~PYTHON
      from invoke import run, task

      @task
      def clean(ctx, extra=''):
          patterns = ['foo']
          if extra:
              patterns.append(extra)
          for pattern in patterns:
              run("rm -rf {}".format(pattern))
    PYTHON
    (testpath/"foo/bar").mkpath
    (testpath/"baz").mkpath
    system bin/"invoke", "clean"
    refute_path_exists testpath/"foo", "\"pyinvoke clean\" should have deleted \"foo\""
    assert_path_exists testpath/"baz", "pyinvoke should have left \"baz\""
    system bin/"invoke", "clean", "--extra=baz"
    refute_path_exists testpath/"foo", "\"pyinvoke clean-extra\" should have still deleted \"foo\""
    refute_path_exists testpath/"baz", "pyinvoke clean-extra should have deleted \"baz\""
  end
end
