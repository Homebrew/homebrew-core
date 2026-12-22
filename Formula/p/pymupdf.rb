class Pymupdf < Formula
  include Language::Python::Virtualenv

  desc "Python bindings for the PDF toolkit and renderer MuPDF"
  homepage "https://pymupdf.readthedocs.io/en/latest/"
  url "https://files.pythonhosted.org/packages/55/d5/4e1626771ae35ac35e5b26672fbd1e599b7aac6d57697136bc0336bbd61d/pymupdf-2.3.tar.gz"
  sha256 "607f9569ee023828625fe97fe3e2529a111a9e82841b33f3398acfa742cfca87"
  license "AGPL-3.0-only"
  compatibility_version 1

  bottle do
    manifest_sha256 "155adbea8b444197e3949be0b7fbc1fd24bb42c405af12f0e3f3cdf24367cdd5"
    sha256 cellar: :any, arm64_golden_gate: "d8c8681761e59666783970fb78f0dca1aff623c1e4b7411167588dce8d2349fa"
    sha256 cellar: :any, arm64_tahoe:       "2d1f0e83845613b4044cd99cb1b6a71e4a236d6f3b6a1f9630ac37f42d395b70"
    sha256 cellar: :any, arm64_sequoia:     "a2b7e45a95518171264061f0457e103e4b97d2f5844e6c0db99e4c43b7fa1165"
    sha256 cellar: :any, arm64_linux:       "8ae04a2bb61ec6cef9bbd1db87ec637a15831cb865fc19701dbc3f5449d14dab"
    sha256 cellar: :any, x86_64_linux:      "0f9937c59086de0bce0ba7d6e7c00ae51ee5feb2798fd6643ae39307862a07e1"
  end

  depends_on "freetype" => :build
  depends_on "swig" => :build
  depends_on "mupdf"
  depends_on "python@3.15"

  resource "pipcl" do
    url "https://files.pythonhosted.org/packages/1c/9d/d797318cf82fff625670bbbf88a722d87299c9d8f3fc8372603713ac0af4/pipcl-13.tar.gz"
    sha256 "286aba9785463c83659a565210a82a77896195d3303bff0542e825479b56daf2"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  allow_network_access! :build

  def install
    venv = virtualenv_create(buildpath/"build-deps", python3)
    venv.pip_install resources
    ENV.prepend_path "PYTHONPATH", venv.site_packages

    # Makes setup skip build stage for mupdf
    # https://github.com/pymupdf/PyMuPDF/blob/1.20.0/setup.py#L447
    ENV["PYMUPDF_SETUP_MUPDF_BUILD"] = ""
    ENV["PYMUPDF_INCLUDES"] = "#{formula_opt_include("mupdf")}:#{formula_opt_include("freetype")}/freetype2"
    ENV["PYMUPDF_SETUP_SWIG"] = formula_opt_bin("swig")/"swig"

    mupdf_libpath = formula_opt_lib("mupdf").to_s
    ENV["PYMUPDF_MUPDF_LIB"] = mupdf_libpath
    ENV.append "LDFLAGS", "-Wl,-rpath,#{mupdf_libpath}" if OS.mac?

    # The core bindings are built as pymupdf-lite in 2.x, without the optional layout/LLM components.
    system python3, "-m", "pip", "install", *std_pip_args, "."
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      import sys
      from pathlib import Path

      import pymupdf

      in_pdf = sys.argv[1]
      out_png = sys.argv[2]

      # Convert first page to PNG
      pdf_doc = pymupdf.open(in_pdf)
      pdf_page = pdf_doc.load_page(0)
      png_bytes = pdf_page.get_pixmap().tobytes()

      Path(out_png).write_bytes(png_bytes)
    PYTHON

    in_pdf = test_fixtures("test.pdf")
    out_png = testpath/"test.png"

    system python3, testpath/"test.py", in_pdf, out_png
    assert_path_exists out_png
  end
end
