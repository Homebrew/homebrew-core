class Pynitrokey < Formula
  include Language::Python::Virtualenv

  desc "Python client for Nitrokey devices"
  homepage "https://github.com/Nitrokey/pynitrokey"
  url "https://files.pythonhosted.org/packages/72/2f/fa845b64c2fa795a36656c3ac9a24569810fbe0d5510650cec7695a7d3e8/pynitrokey-0.15.1.tar.gz"
  sha256 "005ce92e2d0b91481bda36f205716056eedab5490a2cfb6577e19eb1ea5558f7"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "7254e4329d7b4b9a6fabe0792bf3816f9012a220d026ed809ba753d5db6fb9ca"
    sha256 cellar: :any, arm64_golden_gate: "d68e45cd9b7c07800fafc00369f29b597b3f5b947c5ce0ba67ee8a7bb2253ec1"
    sha256 cellar: :any, arm64_tahoe:       "e213609ed18775fc076cc907693aa3bc99c84f8d4c6a25ea6f01d66b4248360b"
    sha256 cellar: :any, arm64_sequoia:     "4ac15ed696e695ca83c3e2d4fa31c00deb30aa7db557869e371cd0ea2bc29cbd"
    sha256 cellar: :any, arm64_linux:       "f4f79fc79f1ffff1167ba4a8d560b6e9653eb4609b69aea7f9bc5e2c4cc72429"
    sha256 cellar: :any, x86_64_linux:      "61edd9ef6f1bee65cd994b49314dc27f5fa1b4d20c4f920f02719fd3ba66a371"
  end

  depends_on "pkgconf" => :build # for hidapi resource
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "hidapi"
  depends_on "libusb" => :no_linkage # for libusb1 and pyusb
  depends_on "python@3.15"

  on_linux do
    depends_on "libffi"
  end

  pypi_packages exclude_packages: %w[certifi cryptography]

  resource "cffi" do
    url "https://files.pythonhosted.org/packages/9e/ef/008a1939e372c06329a3fce4279c02f328488f3526744906eeec3da7ad5f/cffi-2.1.1.tar.gz"
    sha256 "dd31f52ea1086513bb9df30f8fcee9b8918323ae067a3d5b78bc826a000712be"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "crcmod" do
    url "https://files.pythonhosted.org/packages/6b/b0/e595ce2a2527e169c3bcd6c33d2473c1918e0b7f6826a043ca1245dd4e5b/crcmod-1.7.tar.gz"
    sha256 "dc7051a0db5f2bd48665a990d3ec1cc305a466a77358ca4492826f41f283601e"
  end

  resource "fido2" do
    url "https://files.pythonhosted.org/packages/c8/1e/e6e7aaa9845e1353e529b415a63728f905554d4b2a63bd2ce1e8d2403f6a/fido2-2.3.0.tar.gz"
    sha256 "59e49df81d8f471966648e694be02f21a7ca2e4eb2fac3a03da6db8c54aa56d8"
  end

  resource "fire" do
    url "https://files.pythonhosted.org/packages/c0/00/f8d10588d2019d6d6452653def1ee807353b21983db48550318424b5ff18/fire-0.7.1.tar.gz"
    sha256 "3b208f05c736de98fb343310d090dcc4d8c78b2a89ea4f32b837c586270a9cbf"
  end

  resource "hidapi" do
    url "https://files.pythonhosted.org/packages/47/72/21ccaaca6ffb06f544afd16191425025d831c2a6d318635e9c8854070f2d/hidapi-0.14.0.post4.tar.gz"
    sha256 "48fce253e526d17b663fbf9989c71c7ef7653ced5f4be65f1437c313fb3dbdf6"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "intelhex" do
    url "https://files.pythonhosted.org/packages/66/37/1e7522494557d342a24cb236e2aec5d078fac8ed03ad4b61372586406b01/intelhex-2.3.0.tar.gz"
    sha256 "892b7361a719f4945237da8ccf754e9513db32f5628852785aea108dcd250093"
  end

  resource "libusb1" do
    url "https://files.pythonhosted.org/packages/89/35/f9d2a990d092d647b47540cd229e1d68432c0f51183484ca189612a4824c/libusb1-3.4.0.tar.gz"
    sha256 "9cf5638506d54f21bf36550d97ea63189111a23c4d8078f630103a2052135f45"
  end

  resource "nethsm" do
    url "https://files.pythonhosted.org/packages/03/34/fab0e55d5fce58818ace583cff5a577ddf0f8307cec747cb0589ddd3aabd/nethsm-3.1.0.tar.gz"
    sha256 "ad2778683ca77a5aaf3cc07eaefcc42cd3217eecd8409a912c2128d4c688a1e6"
  end

  resource "nitrokey" do
    url "https://files.pythonhosted.org/packages/7a/f1/fdcc5c66382460d2d4c3d0655626dc41756927f79639bdee3285d591ca1a/nitrokey-0.5.2.tar.gz"
    sha256 "73fd50d150bbb0ffa6d9a368776d363c0575d09b8a7e958679d6ba9df348076f"
  end

  resource "nkdfu" do
    url "https://files.pythonhosted.org/packages/32/db/049729ecff39ad9d27fc9541abe4ade2c44e565706dcb4819e55f394415b/nkdfu-0.2.tar.gz"
    sha256 "f25f75ddd382c47285b6943cde9f51577b1496ed284f93d58b5e054ae609f5f8"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/66/70/e908e9c5e52ef7c3a6c7902c9dfbb34c7e29c25d2f81ade3856445fd5c94/protobuf-6.33.6.tar.gz"
    sha256 "a6768d25248312c297558af96a9f9c929e8c4cee0659cb07e780731095f38135"
  end

  resource "pycparser" do
    url "https://files.pythonhosted.org/packages/cb/27/eeb9f307bf07060f3d9f9aa0fb8c15b01bdfded0a941e4b2719c7f94cacd/pycparser-3.12.tar.gz"
    sha256 "f03387877eab82ce01bbdfd0ba7252ee55a90b1c708d5129e2ce915475cf1db6"
  end

  resource "pyserial" do
    url "https://files.pythonhosted.org/packages/1e/7d/ae3f0a63f41e4d2f6cb66a5b57197850f919f59e558159a4dd3a818f5082/pyserial-3.5.tar.gz"
    sha256 "3c77e014170dfffbd816e6ffc205e9842efb10be9f58ec16d3e8675b4925cddb"
  end

  resource "pyusb" do
    url "https://files.pythonhosted.org/packages/00/6b/ce3727395e52b7b76dfcf0c665e37d223b680b9becc60710d4bc08b7b7cb/pyusb-1.3.1.tar.gz"
    sha256 "3af070b607467c1c164f49d5b0caabe8ac78dbed9298d703a8dbf9df4052d17e"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "semver" do
    url "https://files.pythonhosted.org/packages/bd/06/bef2db55012e56fc92c0fa9dd29feb5f2af4936a0e171c54d30949ff47ce/semver-3.2.2.tar.gz"
    sha256 "ac792a1e542488942e6f13c86a5357c32aa2563a7c5f40b05fd5ff6ef6049dc1"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "termcolor" do
    url "https://files.pythonhosted.org/packages/ec/5c/8e81131dd555c64be29dd764533d6ad6ea716416f0c8818bf11d2ab87516/termcolor-3.4.0.tar.gz"
    sha256 "06089fbd67abe6b4b3547771a2119880ddec0da03b2649c4462d2b9a94b05af5"
  end

  resource "tlv8" do
    url "https://files.pythonhosted.org/packages/bb/89/6df40b0c5fd9a1c30711f569bd31446f89d1de6d23948b391775f6784d94/tlv8-0.10.0.tar.gz"
    sha256 "7930a590267b809952272ac2a27ee81b99ec5191fa2eba08050e0daee4262684"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! :build

  def install
    venv = virtualenv_install_with_resources without: "nkdfu"

    # flit_core 4 dropped the legacy `[tool.flit.metadata]` table used by nkdfu 0.2
    # which does not pin the version of flit_core correctly
    resource("nkdfu").stage do
      inreplace "pyproject.toml", 'requires = ["flit_core"]', 'requires = ["flit_core<4"]'
      venv.pip_install Pathname.pwd
    end

    generate_completions_from_executable(bin/"nitropy", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nitropy version")
    assert_match "'Nitrokey 3' keys", shell_output("#{bin}/nitropy list")
  end
end
