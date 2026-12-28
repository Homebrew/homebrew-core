class Gyb < Formula
  include Language::Python::Shebang
  include Language::Python::Virtualenv

  desc "CLI for backing up and restoring Gmail messages"
  homepage "https://github.com/GAM-team/got-your-back/"
  # Check gyb.py imports for any changes. Update `pypi_packages` (if necessary)
  # and then run `brew update-python-resources gyb`.
  url "https://github.com/GAM-team/got-your-back/archive/refs/tags/v1.98.tar.gz"
  sha256 "4603747219a6555ca32eec31cf3fce9e015109f59b43b24c3139f81d6174692e"
  license "Apache-2.0"
  head "https://github.com/GAM-team/got-your-back.git", branch: "main"

  # This regex limits the length of the major version to avoid a date-based tag
  # (20250831.221201).
  livecheck do
    url :stable
    regex(/^v?(\d{,3}(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "ca048678e8534e9938f58a8fd6aacc844b6e7a8c7420391d1109cb0185164ad3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d4e711d50350b9c96c23618cbed520d84b4ac789739a61da98cf8d2d8015677b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3c632f45a0e07f4124765b6401a6405f5c9154d9e8472ea0def244f42bf80e97"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82323a0defbcc6eb96769588f4bf351d88baf2c16c230dfec66b31c14f2348f9"
    sha256 cellar: :any,                 arm64_linux:       "a59646725d16331b0618122068b89bc83c49d10aa4ec20f0d706056011782b5f"
    sha256 cellar: :any,                 x86_64_linux:      "d6b5869af6e9d70238333818865c433eeaba4386c59773fabaf47e57bde768b1"
  end

  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "python@3.15"

  pypi_packages package_name:     "",
                exclude_packages: %w[certifi cryptography],
                extra_packages:   %w[google-api-python-client google-auth google-auth-httplib2
                                     google-auth-oauthlib httplib2]

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "google-api-core" do
    url "https://files.pythonhosted.org/packages/32/28/cf3f3082e69cb8aaa230a67fd0c346e9147ae362584497ac971b6799f646/google_api_core-2.46.2.tar.gz"
    sha256 "5904871e1779d85dbf44768ec8f3927c736816bc4a18ad824e2aa18e9e91623f"
  end

  resource "google-api-python-client" do
    url "https://files.pythonhosted.org/packages/7c/e3/a1183f0ad986e18615ceab97436b00ad7ebef44465f02235733063dba448/google_api_python_client-2.204.1.tar.gz"
    sha256 "3ceead4353da46a8f9ee8b72e8685a548e9def14ccb4bb98b53d5f869c2f2391"
  end

  resource "google-auth" do
    url "https://files.pythonhosted.org/packages/26/2b/92aed12f9db3d91370db1d0b6245f13a98154a1606080fdf97c6cdca41dc/google_auth-2.63.7.tar.gz"
    sha256 "98b2b03bdd951e643512e34d3da528c1a7af85d4d2fead61512c3f5a89a3b944"
  end

  resource "google-auth-httplib2" do
    url "https://files.pythonhosted.org/packages/bb/6d/a511ca64d5412850e351bdec6bb224e5090749bd85c186135e8fdb4fd85a/google_auth_httplib2-0.4.4.tar.gz"
    sha256 "b931de392c20cfaa351cd789274922bd8cdc001e0e9e96de31b39d71347f8e16"
  end

  resource "google-auth-oauthlib" do
    url "https://files.pythonhosted.org/packages/fc/57/8955d928f3279af1d66e064130ae401b986f93e592fb19144c321fe3533a/google_auth_oauthlib-1.6.0.tar.gz"
    sha256 "654fa95d015fd3968167fcb10251759b2becf07afde10f4c5fd33f09661e66b3"
  end

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
  end

  resource "httplib2" do
    url "https://files.pythonhosted.org/packages/93/da/affa4b2adc11468c7d88d9b4258cac432479046edcf212284b55d4528593/httplib2-0.32.1.tar.gz"
    sha256 "37900eb8a74576bd99fc39ae1dc8409f95f965d45b56cbcb2194bb55f58a90e1"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "oauthlib" do
    url "https://files.pythonhosted.org/packages/33/17/2bb072de0b990303c985f26869fd47bb179024a051f47e7f9d208eb92f8e/oauthlib-4.0.1.tar.gz"
    sha256 "3d73febdb6faa00f277c81fb04be7b7586fb96fc3b7f0b9c772dada69a25ede7"
  end

  resource "opentelemetry-api" do
    url "https://files.pythonhosted.org/packages/ce/34/4c10355ecd42186c1b6585ec1bb8515e7ea2b62aa271664feb60f723e9e1/opentelemetry_api-1.46.2.tar.gz"
    sha256 "8d740299afccbd592fce4e3b37cb48f5f4719ed1ace5415b6e5db9654725ad16"
  end

  resource "proto-plus" do
    url "https://files.pythonhosted.org/packages/46/70/783e33ffbb4466cc154a94f79b869b92a451e2bd45605054e68ff68b7af6/proto_plus-1.29.0.tar.gz"
    sha256 "cfb4e62ad7e13dd18f346cabbda00cab39930d36a05791fd81ddb074d6ee884f"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/09/7c/fce343fae4aba7b09f027d29c98eb005dc464f7ba12eb3b6b43187c3a178/protobuf-7.37.1.tar.gz"
    sha256 "31850dc4fd9169be656bcf8f02821cf58f952e50470e5d528490e07d0cdf6019"
  end

  resource "pyasn1" do
    url "https://files.pythonhosted.org/packages/88/7e/3c0da41061a2021cac7cd524fd57092adbe5b515e8bf9005702e366802e2/pyasn1-0.6.5.tar.gz"
    sha256 "6b11616a6bcf3a40e635f082bb232fa57b5e0dd7f517bd7ddd69ec3794508a47"
  end

  resource "pyasn1-modules" do
    url "https://files.pythonhosted.org/packages/e9/e6/78ebbb10a8c8e4b61a59249394a4a594c1a7af95593dc933a349c8d00964/pyasn1_modules-0.4.2.tar.gz"
    sha256 "677091de870a80aae844b1ca6134f54652fa2c8c5a52aa396440ac3106e941e6"
  end

  resource "pyparsing" do
    url "https://files.pythonhosted.org/packages/c7/e0/19c8f1e51bdf2c0d288cf7a626aaec489fe1f523510b9a2844bbbc36b74e/pyparsing-3.3.4.tar.gz"
    sha256 "dc235457bb2f8ec8dd7c902195634c4287a65c7a8cd616570a530538299fc260"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "requests-oauthlib" do
    url "https://files.pythonhosted.org/packages/42/f2/05f29bc3913aea15eb670be136045bf5c5bbf4b99ecb839da9b422bb2c85/requests-oauthlib-2.0.0.tar.gz"
    sha256 "b3dffaebd884d8cd778494369603a9e7b58d29111bf6b41bdc2dcd87203af4e9"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "uritemplate" do
    url "https://files.pythonhosted.org/packages/98/60/f174043244c5306c9988380d2cb10009f91563fc4b31293d27e17201af56/uritemplate-4.2.0.tar.gz"
    sha256 "480c2ed180878955863323eea31b0ede668795de182617fef9c6ca09e6ec9d0e"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! [:build, :test]

  def install
    # change user config location from default of executable own path
    inreplace "gyb.py", "default=getProgPath()",
                        "default='#{pkgetc}'"

    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources

    rw_info = python_shebang_rewrite_info(venv.root/"bin/python")
    rewrite_shebang rw_info, "gyb.py"
    # Keep upstream's CA bundle beside the script.
    libexec.install "cacerts.pem", "gyb.py" => "gyb"
    bin.install_symlink libexec/"gyb"
    venv.site_packages.install buildpath.glob("*.py")
    pkgetc.mkpath
  end

  def caveats
    "Default config_folder: #{pkgetc}"
  end

  test do
    assert_match version.to_s, pipe_output("#{bin}/gyb --version 2>&1")
    # Below throws a bad exit code but we can check it actually is failing
    # for the right reasons by asserting. --version never fails even if
    # resources are missing or outdated/too new/etc.
    assert_match "ERROR: --email is required.", shell_output(bin/"gyb", 1)
  end
end
