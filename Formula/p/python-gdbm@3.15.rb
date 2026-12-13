class PythonGdbmAT315 < Formula
  desc "Python interface to gdbm"
  homepage "https://www.python.org/"
  url "https://www.python.org/ftp/python/3.15.3/Python-3.15.3.tgz"
  sha256 "c2ff884704a084b8c9ef7b63f4ab2f1c533901fad36be52cfac6835be8e6baf6"
  license "Python-2.0"

  livecheck do
    formula "python@3.15"
  end

  bottle do
    manifest_sha256 "90c6931aa8195f8cc3d7358b0f9548206453eb2d1f2368fa3b0df0e48d5002c1"
    sha256 cellar: :any, arm64_golden_gate: "8615f3dc07eddf8bcf730668de65377b31bbfc4093431231b271c8df74d7a25f"
    sha256 cellar: :any, arm64_tahoe:       "7f23031c9396dfb90e2f0085571354d301eb3e71254b8abd6527107cf153486e"
    sha256 cellar: :any, arm64_sequoia:     "5a3178b19ae3172fdca3fbaa2a0e2520520de255754fff64d4614bdb59e59a09"
    sha256               arm64_linux:       "5c50b26a59f09b907ab67ed41d293b58eda397bcde4c4f03537446c2c3e515fe"
    sha256               x86_64_linux:      "eb142697fbebdc9f98fa2cc80ec3de3fc858f28bc5560eb3cd63852d047e7ed0"
  end

  # https://devguide.python.org/versions/#versions
  deprecate! date: "2031-11-01", because: :deprecated_upstream
  disable! date: "2032-11-01", because: :deprecated_upstream

  depends_on "gdbm"
  depends_on "python@3.15"

  def install
    xy = Language::Python.major_minor_version python3
    python_include = if OS.mac?
      Formula["python@#{xy}"].opt_frameworks/"Python.framework/Versions/#{xy}/include/python#{xy}"
    else
      formula_opt_include("python@#{xy}")/"python#{xy}"
    end

    (buildpath/"Modules/pyproject.toml").write <<~TOML
      [project]
      name = "gdbm"
      version = "#{version}"
      description = "#{desc}"

      [tool.setuptools]
      packages = []

      [[tool.setuptools.ext-modules]]
      name = "_gdbm"
      sources = ["_gdbmmodule.c"]
      include-dirs = ["#{formula_opt_include("gdbm")}", "#{python_include}/internal"]
      libraries = ["gdbm"]
      library-dirs = ["#{formula_opt_lib("gdbm")}"]
    TOML

    (buildpath/"Modules/pyproject.toml").append_lines <<~TOML if OS.linux?
      [[tool.setuptools.ext-modules]]
      name = "_dbm"
      sources = ["_dbmmodule.c"]
      include-dirs = ["#{formula_opt_include("gdbm")}", "#{python_include}/internal"]
      libraries = ["gdbm_compat"]
      library-dirs = ["#{formula_opt_lib("gdbm")}"]
      extra-compile-args = ["-DUSE_GDBM_COMPAT", "-DHAVE_GDBM_DASH_NDBM_H"]
    TOML

    system python3, "-m", "pip", "install", *std_pip_args(prefix: false, build_isolation: true),
                                            "--target=#{libexec}", "./Modules"
    rm_r libexec.glob("*.dist-info")
  end

  test do
    testdb = testpath/"test.db"
    system python3, "-c", <<~PYTHON
      import dbm.gnu

      with dbm.gnu.open("#{testdb}", "n") as db:
        db["testkey"] = "testvalue"

      with dbm.gnu.open("#{testdb}", "r") as db:
        assert db["testkey"] == b"testvalue"
    PYTHON

    return unless OS.linux?

    (testpath/"dbm_test.py").write <<~PYTHON
      import dbm

      with dbm.ndbm.open("test", "c") as db:
        db[b"foo \\xbd"] = b"bar \\xbd"
      with dbm.ndbm.open("test", "r") as db:
        assert list(db.keys()) == [b"foo \\xbd"]
        assert b"foo \\xbd" in db
        assert db[b"foo \\xbd"] == b"bar \\xbd"
    PYTHON
    system python3, "dbm_test.py"
  end
end
