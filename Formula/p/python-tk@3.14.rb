class PythonTkAT314 < Formula
  desc "Python interface to Tcl/Tk"
  homepage "https://www.python.org/"
  url "https://www.python.org/ftp/python/3.14.11/Python-3.14.11.tgz"
  sha256 "f5ef0f2eee3292c1f4bc08318f5325fa1fbb050d1f1182ec44f261492281a1c4"
  license "Python-2.0"

  livecheck do
    formula "python@3.14"
  end

  bottle do
    manifest_sha256 "4ff8f68acd74c672f6997a08b0124beeed66844b1e5c64a5013393d44ec21af3"
    sha256 cellar: :any, arm64_golden_gate: "2c1fda7e41c7ca2927b7e8089a05fbf8da3eb6c53842d142de482ece18210ff1"
    sha256 cellar: :any, arm64_tahoe:       "e5e2c84e919a90786228c9099624ff6d5a23fc2123e29f5897092c11018632f3"
    sha256 cellar: :any, arm64_sequoia:     "2d8f80bfbd273b3542849b8c7a349e50b80252f4540f6e484bcf43b3efd0c05b"
    sha256               arm64_linux:       "6d7a489373dc1f88980d609c89d80a3b79023b440118d60d6a9fa084bb91a875"
    sha256               x86_64_linux:      "5a2449284a039a0967e6967806ebedb584c3884c45757bb15e2f0c60cb6d2369"
  end

  # https://devguide.python.org/versions/#versions
  deprecate! date: "2030-11-01", because: :deprecated_upstream
  disable! date: "2031-11-01", because: :deprecated_upstream

  depends_on "python@3.14"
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
