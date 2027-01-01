class Diffoscope < Formula
  include Language::Python::Virtualenv

  desc "In-depth comparison of files, archives, and directories"
  homepage "https://diffoscope.org"
  url "https://files.pythonhosted.org/packages/71/a1/017d1fea10b163209babea31408773779b31c32e52915180cf0c0f0a692a/diffoscope-344.tar.gz"
  sha256 "37e2191e5ea565e2feacfb8caa9e8761963224ec6008b1b4383f672bb6a5a4de"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "46345dffe12c7b8fc748e1ea197db52926b1d25bfa671456acc6b2ce626fc247"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93fb782945df11c858fca1cf9fb01e26e7995cbf05ebd7c852b97edc99615cef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93fb782945df11c858fca1cf9fb01e26e7995cbf05ebd7c852b97edc99615cef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93fb782945df11c858fca1cf9fb01e26e7995cbf05ebd7c852b97edc99615cef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea4ef1aec1471cfa27912031e6ba9cd5b6b76e8c8fd676b381e137c971a71436"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "496d02c1ff53f2e66d947ba13f1bab640537a06915820885366f93ac70f27c46"
  end

  depends_on "libarchive"
  depends_on "libmagic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name: "diffoscope[cmdline]"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/81/49/ed5eda857def796df933e7f09e44af15f585408f5baa80fe0415197ff751/argcomplete-3.9.3.tar.gz"
    sha256 "4a5c5e3fa695b75c0d8691c9240d9720c076f22590009f34f3ee5695f8bef138"
  end

  resource "libarchive-c" do
    url "https://files.pythonhosted.org/packages/26/23/e72434d5457c24113e0c22605cbf7dd806a2561294a335047f5aa8ddc1ca/libarchive_c-5.3.tar.gz"
    sha256 "5ddb42f1a245c927e7686545da77159859d5d4c6d00163c59daff4df314dae82"
  end

  resource "progressbar" do
    url "https://files.pythonhosted.org/packages/a3/a6/b8e451f6cff1c99b4747a2f7235aa904d2d49e8e1464e0b798272aa84358/progressbar-2.5.tar.gz"
    sha256 "5d81cb529da2e223b53962afd6c8ca0f05c6670e40309a7219eacc36af9b6c63"
  end

  resource "python-magic" do
    url "https://files.pythonhosted.org/packages/da/db/0b3e28ac047452d079d375ec6798bf76a036a08182dbb39ed38116a49130/python-magic-0.4.27.tar.gz"
    sha256 "c1ba14b08e4a5f5c31a302b7721239695b2f0f058d125bd5ce1ee36b9d9d3c3b"
  end

  allow_network_access! :build

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources
    venv.pip_install buildpath

    bin.install libexec/"bin/diffoscope"
    libarchive = formula_opt_lib("libarchive")/shared_library("libarchive")
    bin.env_script_all_files(libexec/"bin", LIBARCHIVE: libarchive)
  end

  test do
    (testpath/"test1").write "test"
    cp testpath/"test1", testpath/"test2"
    system bin/"diffoscope", "--progress", "test1", "test2"
  end
end
