class PythonTkAT315 < Formula
  desc "Python interface to Tcl/Tk"
  homepage "https://www.python.org/"
  url "https://www.python.org/ftp/python/3.15.3/Python-3.15.3.tgz"
  sha256 "c2ff884704a084b8c9ef7b63f4ab2f1c533901fad36be52cfac6835be8e6baf6"
  license "Python-2.0"

  livecheck do
    formula "python@3.15"
  end

  bottle do
    manifest_sha256 "55d33ef6375491c8711dbdb8731184547427790247fce33f2bd617aa578a173c"
    sha256 cellar: :any, arm64_golden_gate: "cdb778b6606a813f062271e08d5c9e49dd6661eb28c34aa20bbca1355da5ce97"
    sha256 cellar: :any, arm64_tahoe:       "948bcfb6bf0e5e8ba874e118037d4a3a3512110683456ba2f0637378a9cebca1"
    sha256 cellar: :any, arm64_sequoia:     "22da43741a78c39cfa3da51498bba80d5b8d4520c786ee5294ff04794f6fd184"
    sha256               arm64_linux:       "ba4db0817dc64dcbfec6135bcc584bbebe74eb632d9dcaae39242e3fb68229f3"
    sha256               x86_64_linux:      "7f253731cdfcd1f9f32fe76ab80270f938e70a019dabda94c5e1d67a31b81564"
  end

  # https://devguide.python.org/versions/#versions
  deprecate! date: "2031-11-01", because: :deprecated_upstream
  disable! date: "2032-11-01", because: :deprecated_upstream

  depends_on "python@3.15"
  depends_on "tcl-tk"

  def install
    xy = Language::Python.major_minor_version python3
    python_include = if OS.mac?
      Formula["python@#{xy}"].opt_frameworks/"Python.framework/Versions/#{xy}/include/python#{xy}"
    else
      formula_opt_include("python@#{xy}")/"python#{xy}"
    end

    tcltk_version = Formula["tcl-tk"].any_installed_version.major_minor
    (buildpath/"Modules/pyproject.toml").write <<~TOML
      [project]
      name = "tkinter"
      version = "#{version}"
      description = "#{desc}"

      [tool.setuptools]
      packages = []

      [[tool.setuptools.ext-modules]]
      name = "_tkinter"
      sources = ["_tkinter.c", "tkappinit.c"]
      define-macros = [["WITH_APPINIT", "1"], ["TCL_WITH_EXTERNAL_TOMMATH", "1"]]
      include-dirs = ["#{python_include}/internal", "#{formula_opt_include("tcl-tk")}/tcl-tk"]
      libraries = ["tcl#{tcltk_version}", "tcl#{tcltk_version.major}tk#{tcltk_version}"]
      library-dirs = ["#{formula_opt_lib("tcl-tk")}"]
    TOML
    system python3, "-m", "pip", "install", *std_pip_args(prefix: false, build_isolation: true),
                                            "--target=#{libexec}", "./Modules"
    rm_r libexec.glob("*.dist-info")
  end

  test do
    system python3, "-c", "import tkinter"
  end
end
