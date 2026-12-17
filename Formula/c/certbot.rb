class Certbot < Formula
  include Language::Python::Virtualenv

  desc "Tool to obtain certs from Let's Encrypt and autoenable HTTPS"
  homepage "https://certbot.eff.org/"
  url "https://files.pythonhosted.org/packages/70/1f/8dec7868252e6281f46083208dc627ac9205068291d89e0bfe272e91b912/certbot-5.12.0.tar.gz"
  sha256 "e97419410ef125091882fbd8b14229d3a743c563724a354d682ad639a45fee96"
  license "Apache-2.0"
  head "https://github.com/certbot/certbot.git", branch: "main"

  bottle do
    manifest_sha256 "0d844eefb085c51eaede7106d5f403a153cad7b71c39e8ea3dd5bf5fc9b3d68e"
    sha256 cellar: :any, arm64_golden_gate: "563bb3f6ef55ff341fdcacfee2fb1681cb31b6925b9702e069616ec7682cadb9"
    sha256 cellar: :any, arm64_tahoe:       "707fa74158ba29bbd1abd1b28729439ad62696d362ba60b2caa2b076d0c53da1"
    sha256 cellar: :any, arm64_sequoia:     "fc2028c3c83e905a195178d83c2ed388c599b9084e7df2cb0547487a095ab25f"
    sha256 cellar: :any, arm64_linux:       "1d1b4a92b9fffd93eb4452661658a7a08443166f9f2a6917e520dbf390c9c62c"
    sha256 cellar: :any, x86_64_linux:      "e1d415426ac4960966ccdd0901f6a830965deb36c427bec2cd86342ce51e8b49"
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
    url "https://files.pythonhosted.org/packages/99/81/49e711f49eb0625546bc07aaecba113a0fa8b4063c6cd61541fd5d145180/acme-5.12.0.tar.gz"
    sha256 "e4270f5c0b9d1999ccac9ea8eda5b183cd29ac9832daaf3edf37765187644b50"
  end

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "certbot-apache" do
    url "https://files.pythonhosted.org/packages/28/8f/501dfbbed0208fb24bac13a1d9b389fa3572f38a04fb3f09c262e44ac6e0/certbot_apache-5.12.0.tar.gz"
    sha256 "237819f8c5cd4d97743ed343352bfb8edfffc28467ce3a7c8f5f531013ee7c42"
  end

  resource "certbot-dns-cloudflare" do
    url "https://files.pythonhosted.org/packages/a2/7e/3073c3e4429422ba51cd631ab7b03662c9ce19b27e0556e41b9d6d4719ed/certbot_dns_cloudflare-5.12.0.tar.gz"
    sha256 "32c249d2d7b7fb289ce78c57c00c21de14a12cd9114491a389033e8922d5570b"
  end

  resource "certbot-nginx" do
    url "https://files.pythonhosted.org/packages/a3/f0/4ff09214430f80f831068b16fc6c52eefd4742555106fa8e0d19a7623c23/certbot_nginx-5.12.0.tar.gz"
    sha256 "45bbcc2faa26b914e61dbcdd385a7cc64790e336938e3eaa0db028ea4ce4ea95"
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
    url "https://files.pythonhosted.org/packages/e4/11/b213bebff182584360cb8d17c72c1677fec5c5c228de439e63bcf8ab1c8f/pyparsing-3.3.3.tar.gz"
    sha256 "928ae7e20211f3b6f3915a72f06a0cfd29ab9d24279dd6346b6b1a7146397d36"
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
