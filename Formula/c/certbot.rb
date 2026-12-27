class Certbot < Formula
  include Language::Python::Virtualenv

  desc "Tool to obtain certs from Let's Encrypt and autoenable HTTPS"
  homepage "https://certbot.eff.org/"
  url "https://files.pythonhosted.org/packages/70/97/ee9e9f49116bc8aa45c9360e92ebda74579308159941c08a05cc8da40689/certbot-5.12.1.tar.gz"
  sha256 "d67de28e1016ccdcd050d5fda8e95718d5692db6171509936dcd01e10ee83693"
  license "Apache-2.0"
  head "https://github.com/certbot/certbot.git", branch: "main"

  bottle do
    manifest_sha256 "3b1a11c63c07eae5375efc7d6385e8036b6edffe9aecf7809da0116ef8e2d39b"
    sha256 cellar: :any, arm64_golden_gate: "8a95cbe5c7cd46a0c73b0ae2cfcd1ac41dbb7ce8c2461f2b5774359a756aef54"
    sha256 cellar: :any, arm64_tahoe:       "1d5c42e321b00773b878cfd66683b258f5d5d77f4649f89fff4dcc47c2a617e8"
    sha256 cellar: :any, arm64_sequoia:     "b837a60e91a756708b4394cd77adc6fb157405efc88712a33b214d0676437b0e"
    sha256 cellar: :any, arm64_linux:       "3f47fb3be6d3b51d3256590142f0badbde198cfdeb0e2c8169b0e73f7f4c2ca9"
    sha256 cellar: :any, x86_64_linux:      "5330199a7d9555248c3b213cfa1f726de7f74bb92386d49f3cc1dd8648914648"
  end

  depends_on "augeas"
  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  uses_from_macos "libffi"

  pypi_packages exclude_packages: ["certifi", "cryptography", "pydantic"],
                extra_packages:   ["certbot-apache", "certbot-nginx", "certbot-dns-cloudflare"]

  resource "acme" do
    url "https://files.pythonhosted.org/packages/f6/53/a857ec55ef21e9ea929ce34190995d9ef81af06bfd440dc24dd059249bcc/acme-5.12.1.tar.gz"
    sha256 "d237d423c546f3de27c39e6d7aa941fd26c3ad58f5cd4d93c03c0d9bff05a924"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "certbot-apache" do
    url "https://files.pythonhosted.org/packages/a3/cb/2115f8bca236aea2669c59aff538df822e5b55f5193ff17013ef3bd0478b/certbot_apache-5.12.1.tar.gz"
    sha256 "ae353b77fa0e2f7259c7a45b79821146f34bf1c1130d20bb9610e11beb252f15"
  end

  resource "certbot-dns-cloudflare" do
    url "https://files.pythonhosted.org/packages/f2/77/8ad73c596fc3d21f3bb1be42a1313aa0d0850a1e761244ed02ecf3fea128/certbot_dns_cloudflare-5.12.1.tar.gz"
    sha256 "e1469d695cf64b4a4346b0ebbd361449971ec9d7a0cae49898204421f42cbc2e"
  end

  resource "certbot-nginx" do
    url "https://files.pythonhosted.org/packages/07/11/8216166d5a0e79a21e280805bbe82380c793f07a48abfcba38bac4851597/certbot_nginx-5.12.1.tar.gz"
    sha256 "70cac49c3841b98ffec9185648d9a07daabe0605f78d1600920b9a05fb3f95f5"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "cloudflare" do
    url "https://files.pythonhosted.org/packages/65/44/83a3c95ae37ab969f21d5afa753c4056deddc81c882f79b87811fcd8db9d/cloudflare-5.11.0.tar.gz"
    sha256 "672ad748a498e3b2dc64aa3a8c370c858b3b44c913b994915bc83db0f0496bb3"
  end

  resource "configargparse" do
    url "https://files.pythonhosted.org/packages/14/94/269624ec6e8fc8fd5ab6a81c208aea9e02327b8874f9bc254f5379d5a2ec/configargparse-1.10.2.tar.gz"
    sha256 "2deb0b3d6d46ff6e3218fcd350127507c5e3c11e21c8072a9fb24531dfc9bd4a"
  end

  resource "configobj" do
    url "https://files.pythonhosted.org/packages/f5/c4/c7f9e41bc2e5f8eeae4a08a01c91b2aea3dfab40a3e14b25e87e7db8d501/configobj-5.0.9.tar.gz"
    sha256 "03c881bbf23aa07bccf1b837005975993c4ab4427ba57f959afdd9d1a2386848"
  end

  resource "distro" do
    url "https://files.pythonhosted.org/packages/fc/f8/98eea607f65de6527f8a2e8885fc8015d3e6f5775df186e443e0964a11c3/distro-1.9.0.tar.gz"
    sha256 "2fa77c6fd8940f116ee1d6b94a2f90b13b5ea8d019b98bc8bafdcabcdd9bdbed"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httpx" do
    url "https://files.pythonhosted.org/packages/9a/d5/b4d2c4d397b7c0222635cd069098f232fb5cba31f6749e77b339e263b52c/httpx-0.29.0.tar.gz"
    sha256 "700928ee6c1f4213795e67c47eba8f8553639069fea89199f71d654e38edc593"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "josepy" do
    url "https://files.pythonhosted.org/packages/62/f0/a6f48bf3f0c3328464f23f711968c4fad685d4fa2b886610f073d5be8e73/josepy-2.4.0.tar.gz"
    sha256 "8fdd9b9303102adfdf08335f2ef0eab830de6adaa3a9a8ef2e06461bf56ae93b"
  end

  resource "parsedatetime" do
    url "https://files.pythonhosted.org/packages/a8/20/cb587f6672dbe585d101f590c3871d16e7aec5a576a1694997a3777312ac/parsedatetime-2.6.tar.gz"
    sha256 "4cb368fbb18a0b7231f4d76119165451c8d2e35951455dfee97c62a87b04d455"
  end

  resource "pyopenssl" do
    url "https://files.pythonhosted.org/packages/ae/f8/288355ae9e0b7e21b600807009cc3494bc90234c643b75c400ec51e9060a/pyopenssl-26.5.1.tar.gz"
    sha256 "390635a570ced549027a8cad18315b2a08c6c6fa06a71d6ad0cd3bb40bb1fcaa"
  end

  resource "pyparsing" do
    url "https://files.pythonhosted.org/packages/c7/e0/19c8f1e51bdf2c0d288cf7a626aaec489fe1f523510b9a2844bbbc36b74e/pyparsing-3.3.4.tar.gz"
    sha256 "dc235457bb2f8ec8dd7c902195634c4287a65c7a8cd616570a530538299fc260"
  end

  resource "pyrfc3339" do
    url "https://files.pythonhosted.org/packages/ab/b1/4c4a57a07bacead52ee3f16e8297dbcc84956592f6f7be8d89ba4302c668/pyrfc3339-2.1.2.tar.gz"
    sha256 "87a8c8567da96b618e5604e9a9e9bf6eaaa9cf676181b78edb63d29a00f110f9"
  end

  resource "python-augeas" do
    url "https://files.pythonhosted.org/packages/44/f6/e09619a5a4393fe061e24a6f129c3e1fbb9f25f774bfc2f5ae82ba5e24d3/python-augeas-1.2.0.tar.gz"
    sha256 "d2334710e12bdec8b6633a7c2b72df4ca24ab79094a3c9e699494fdb62054a10"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! :build

  def install
    if build.head?
      head_packages = %w[acme certbot certbot-apache certbot-nginx certbot-dns-cloudflare]
      venv = virtualenv_create(libexec, python3)
      venv.pip_install resources.reject { |r| head_packages.include? r.name }
      venv.pip_install_and_link head_packages.map { |pkg| buildpath/pkg }
      pkgshare.install buildpath/"certbot/examples"
    else
      virtualenv_install_with_resources
      pkgshare.install buildpath/"examples"
    end
  end

  test do
    assert_match version.to_s, pipe_output("#{bin}/certbot --version 2>&1")
    # This throws a bad exit code but we can check it actually is failing
    # for the right reasons by asserting. --version never fails even if
    # resources are missing or outdated/too new/etc.
    assert_match "Either run as root", shell_output("#{bin}/certbot 2>&1", 1)
  end
end
