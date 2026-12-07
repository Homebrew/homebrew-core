class Beets < Formula
  include Language::Python::Virtualenv

  desc "Music library manager and tagger"
  homepage "https://beets.io/"
  url "https://files.pythonhosted.org/packages/bd/ac/11d73d5dec2255bf4eeb6dbdecd80b6f14578c89f7d0f47b7484961b5501/beets-2.15.0.tar.gz"
  sha256 "667ef8da61e2ca3c61ecfeac7bed6312d1576449f5c984f2156fbc3586202f32"
  license "MIT"
  head "https://github.com/beetbox/beets.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "37ab50dd89d8a209ab824a383f74b32f56e446f4cda07e0198abb28d7cff2a38"
    sha256 cellar: :any, arm64_golden_gate: "a4cc5e3c46f4e3543baa14023dadee80beb67d1e097a81de17f7c5f5921a158a"
    sha256 cellar: :any, arm64_tahoe:       "3c1713c9bf78c79d738adad1d4518e38783775143022d9b2cd86c7fcb20e11d2"
    sha256 cellar: :any, arm64_sequoia:     "1d9ebce6310a960ca48ac9543a3b1d219d70c2fb91b6747523cc04a566499bed"
    sha256 cellar: :any, arm64_linux:       "4b9566fa7646da01dd59e06860e4a3fe673bd1b4093c5a19f307e04eb9403f16"
    sha256 cellar: :any, x86_64_linux:      "72a2c56784dc19a32cafbc4bb6e05a952aaee388e65582657dc2bf0532ff9490"
  end

  depends_on "cython" => :build
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build # for jellyfish
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "numpy" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[certifi numpy]

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "confuse" do
    url "https://files.pythonhosted.org/packages/03/6a/e5d29ede8bbeceee09be1f23659ca321d0bd1c1b4449063a709e97bc3d38/confuse-2.3.1.tar.gz"
    sha256 "b51cd33c36319cf8ab4bade81d16df3e7135af01ffa3f51a60e131b9d5156cd3"
  end

  resource "filetype" do
    url "https://files.pythonhosted.org/packages/bb/29/745f7d30d47fe0f251d3ad3dc2978a23141917661998763bebb6da007eb1/filetype-1.2.0.tar.gz"
    sha256 "66b56cd6474bf41d8c54660347d37afcc3f7d1970648de365c102ef77548aadb"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "jellyfish" do
    url "https://files.pythonhosted.org/packages/b4/61/24eaae3dc47f3d3e2019b230439655db73b320fe7fac6a822e5243a3e25a/jellyfish-1.3.0.tar.gz"
    sha256 "fd77ba8e1c9835d2c56b11bde6765380cbcac333037974c4ba4b60092c383212"
  end

  resource "lap" do
    url "https://files.pythonhosted.org/packages/e7/57/acf44b2f4be1f25eb1c8d07586ea07cfd27f5a6bc95daa7a59f9784bba32/lap-0.5.14.tar.gz"
    sha256 "06488beb256649a291dc1d8bbd11920c8dc70c3e61057645f68131c479a2a549"
  end

  resource "mediafile" do
    url "https://files.pythonhosted.org/packages/e3/02/460b31c20833036d8f171b991ff2f46c7f1dc85c6219e8bf7efca4a9aa5a/mediafile-0.17.0.tar.gz"
    sha256 "80c9003fd25d7096a7237e3b58e6ff018ef67f9c39900feafacabac1742c7d3a"
  end

  resource "mutagen" do
    url "https://files.pythonhosted.org/packages/df/70/1675da133ea92227da41bf5b24e1c66be597ff736a1533ade41da986852f/mutagen-1.48.1.tar.gz"
    sha256 "8f95637ab9f6f305cec6bd1294e197debe207998e3e068596563c74f86b0a173"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/d6/96/549558270586699a271a18b1111482dc3fc39baa0ef61d183e230d2c961d/platformdirs-4.14.9.tar.gz"
    sha256 "c6b188e03ffd4dfe1bf8c4bcb47cd94711af244a9852dbff60297bd753684d5d"
  end

  resource "pyrate-limiter" do
    url "https://files.pythonhosted.org/packages/c0/6b/e7b8b1068c86bd9bc4397b80a0e89a0890706a8441c76df118afac17972e/pyrate_limiter-4.6.0.tar.gz"
    sha256 "9530258e021193e776ff348a95106c88569e033fa43248e5fc484959ae9d4b40"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-ratelimiter" do
    url "https://files.pythonhosted.org/packages/3a/71/aecc6307695ddad2d11f474cd79d79b111ee90dd123d697b76eaa1cd73a1/requests_ratelimiter-0.10.0.tar.gz"
    sha256 "9c1a78d7646caa5ccf211a6c341abd16d329be2c8c35044a418aa9da7c0e7a33"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "unidecode" do
    url "https://files.pythonhosted.org/packages/94/7d/a8a765761bbc0c836e397a2e48d498305a865b70a8600fd7a942e85dcf63/Unidecode-1.4.0.tar.gz"
    sha256 "ce35985008338b676573023acc382d62c264f307c8f7963733405add37ea2b23"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  allow_network_access! :build

  def install
    ENV.append_to_rustflags "-C link-arg=-Wl,-undefined,dynamic_lookup" if OS.mac?
    ENV.append_path "PYTHONPATH", formula_opt_libexec("cython")/Language::Python.site_packages(python3)

    without = ["lap"]
    venv = virtualenv_install_with_resources(without:)

    # Install these without build isolation to avoid building another `numpy`
    without.each { |r| venv.pip_install resource(r), build_isolation: false }
  end

  test do
    (testpath/"config.yaml").write <<~YAML
      directory: #{testpath}/music
      library: #{testpath}/library.db
      import:
        copy: no
        move: no
        quiet: yes
    YAML

    ENV["BEETSDIR"] = testpath.to_s

    system bin/"beet", "import", "-A", "-q", test_fixtures("test.mp3")
    assert_match "Tracks: 1", shell_output("#{bin}/beet stats")
  end
end
