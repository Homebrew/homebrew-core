class Pyinvoke < Formula
  include Language::Python::Virtualenv

  desc "Pythonic task management & command execution"
  homepage "https://www.pyinvoke.org/"
  url "https://files.pythonhosted.org/packages/5d/e0/571b6b1a37cc59d0823f08611066d3aeb7a75683aa72626c26ca1f861f34/invoke-3.0.4.tar.gz"
  sha256 "069f7a26d84a1a269979158ed8af142bb57b2ac506e4c07ca9ee6b63bac40206"
  license "BSD-2-Clause"
  head "https://github.com/pyinvoke/invoke.git", branch: "main"

  bottle do
    manifest_sha256 "876a78c1ca08743218a86f0f6f90d075e4f87884b8f63f856bc449b1f10c7513"
    sha256 cellar: :any_skip_relocation, all: "96178d110ae7f65bbd1a58993ac3cc7ed0df2562dcb896f0a8cb6f9e5e8b59db"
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
