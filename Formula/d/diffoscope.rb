class Diffoscope < Formula
  include Language::Python::Virtualenv

  desc "In-depth comparison of files, archives, and directories"
  homepage "https://diffoscope.org"
  url "https://files.pythonhosted.org/packages/2d/3c/9580b97e8bb18c50f1698660c6fc8c6f4e320ec93194c9504b0f7cccfe33/diffoscope-341.tar.gz"
  sha256 "36639483205251f3f2b8ff94c2dc9da25f91d009c1004d3d42b48474ebb6b2db"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "c7629747d7d803c616a06e8b574caedad2e02820877282a9d8f418d7fd3995e0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a9bc53dcaf436aa345c6e2eea42a49b68f069bfef9ae5b99fc56d481aff3108"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a9bc53dcaf436aa345c6e2eea42a49b68f069bfef9ae5b99fc56d481aff3108"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a9bc53dcaf436aa345c6e2eea42a49b68f069bfef9ae5b99fc56d481aff3108"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4294deb2c03924a9ba12ffa54b4b06c3c4ae9faeeff5e844bbcbb4815298211"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a4294deb2c03924a9ba12ffa54b4b06c3c4ae9faeeff5e844bbcbb4815298211"
  end

  depends_on "libarchive"
  depends_on "libmagic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name: "diffoscope[cmdline]"

  resource "argcomplete" do
    url "https://files.pythonhosted.org/packages/19/0d/ca63f1b8b706c70590d0a4acc9c3c94ea8ed4dd9c83b4f7af195868abe76/argcomplete-3.8.0.tar.gz"
    sha256 "0114d634013e11ac92cc329b3a7d886c3506e98ddc7bb23c99b1782aacc8b8bd"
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
