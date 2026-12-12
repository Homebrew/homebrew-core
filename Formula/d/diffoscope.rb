class Diffoscope < Formula
  include Language::Python::Virtualenv

  desc "In-depth comparison of files, archives, and directories"
  homepage "https://diffoscope.org"
  url "https://files.pythonhosted.org/packages/3b/65/433c68fed941af4c40a60bf01ff60c6ffd827241dd077de27824409f565c/diffoscope-342.tar.gz"
  sha256 "46eff3ae757d6eaae79c88d64db67796cdbb094dca0b516dc93972f0a0d924c1"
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
    url "https://files.pythonhosted.org/packages/5b/cb/cfe53c9a30fdd57bc0bf69b8b25cf3f7b136e871ea381282cf8a77c3da3d/argcomplete-3.9.1.tar.gz"
    sha256 "d69812b827ca8e5fb8fdac2c2732660f23bc5aa79ff2311379ae4d0c547abbe0"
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
