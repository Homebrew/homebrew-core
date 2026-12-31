class Gyb < Formula
  include Language::Python::Virtualenv

  desc "CLI for backing up and restoring Gmail messages"
  homepage "https://github.com/GAM-team/got-your-back/"
  url "https://github.com/GAM-team/got-your-back/archive/refs/tags/v2.2026.1231.1456.tar.gz"
  sha256 "a856a2dad8f83487e968f7a11532cf675fc0e152ead9b946b9b6d0f247f11e25"
  license "Apache-2.0"
  head "https://github.com/GAM-team/got-your-back.git", branch: "main"

  # This regex limits the length of the major version to avoid a date-based tag
  # (20250831.221201).
  livecheck do
    url :stable
    regex(/^v?(\d{,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "53c8cb65c29a7efbc5907f45eb51973b43f94623851bbc149492ec466a5fe796"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e2cd39f41520e89cffb58e7c82cc8c61f0e06f7c0bf55eff9f7b530d38bd0102"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4315a75015809f10d5941095d782c2a2a4bbae6d93e3ee6b8e5700dfde6c788e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e187ce8f63e79cc677f6996f500cc2f1c332ab8d7f7c7b64086d4176454d5dcf"
    sha256 cellar: :any,                 arm64_linux:       "f9440d0331858ccb8e18e73e106c67f362e70d674df91e7e1fdf2f3532ba2e55"
    sha256 cellar: :any,                 x86_64_linux:      "ed2d7aa38821086ba20ec8704f08d56efb5384f4b3c81f3b279f0bb782f4a68c"
  end

  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[certifi cryptography]

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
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

  resource "googleapis-common-protos" do
    url "https://files.pythonhosted.org/packages/62/b6/bc095b23a3e0d978e75c8c18cabe4c11f791837410670e4486f0d539bfba/googleapis_common_protos-1.76.0.tar.gz"
    sha256 "71db0e44a1d4c2dd024ebad44ca67129cc1e2892e4861df466764749d5ef8642"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "h2" do
    url "https://files.pythonhosted.org/packages/e7/85/7c366e69d84c17bb778fe41419e1fbcce3033d5b7ce29bbffff0a98b859f/h2-4.4.1.tar.gz"
    sha256 "4e866ffb1a869ae14dd9b5e6beb5c24a13da0495ad72b65925ded182521c1516"
  end

  resource "hpack" do
    url "https://files.pythonhosted.org/packages/26/5b/fcabf6028144a8723726318b07a32c2f3314acdff6265743cf08a344b18e/hpack-4.2.0.tar.gz"
    sha256 "0895cfa3b5531fc65fe439c05eb65144f123bf7a394fcaa56aa423548d8e45c0"
  end

  resource "httpcore" do
    url "https://files.pythonhosted.org/packages/06/94/82699a10bca87a5556c9c59b5963f2d039dbd239f25bc2a63907a05a14cb/httpcore-1.0.9.tar.gz"
    sha256 "6e34463af53fd2ab5d807f399a9b45ea31c3dfa2276f15a2c3f00afff6e176e8"
  end

  resource "httplib2" do
    url "https://files.pythonhosted.org/packages/93/da/affa4b2adc11468c7d88d9b4258cac432479046edcf212284b55d4528593/httplib2-0.32.1.tar.gz"
    sha256 "37900eb8a74576bd99fc39ae1dc8409f95f965d45b56cbcb2194bb55f58a90e1"
  end

  resource "hyperframe" do
    url "https://files.pythonhosted.org/packages/e1/6c/ff793f5b8bc5e8548f83a26ef776df7490610cd7a6d0678319b3d6aa4e7b/hyperframe-6.2.1.tar.gz"
    sha256 "658cb6ca4f0e58c48650f696e47f77cb4245c717f0ecb26b07eb6adabdc6f12f"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "modern-httplib2" do
    url "https://files.pythonhosted.org/packages/57/75/d0091578f411ee1db1c4ea74f5f7d7a0789c39f3dc47182b3e0cc2bb207d/modern_httplib2-1.32.1.post5.tar.gz"
    sha256 "8e27f0a27b8a6a97d6946e462cd0700d8784f97e76ad6315f14448b61add0b1d"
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

  resource "pysocks" do
    url "https://files.pythonhosted.org/packages/bd/11/293dd436aea955d45fc4e8a35b6ae7270f5b8e00b53cf6c024c83b657a11/PySocks-1.7.1.tar.gz"
    sha256 "3f8804571ebe159c380ac6de37643bb4685970655d3bba243530d6558b799aa0"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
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

  allow_network_access! :build

  def install
    # Upstream only sets the release version when building its own binaries
    inreplace "src/gyb/__init__.py", /^__version__ = .*$/, "__version__ = \"#{version}\"" if build.stable?

    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources
    venv.pip_install buildpath
    (bin/"gyb").write_env_script libexec/"bin/gyb", GYB_CONFIG_DIR: "${GYB_CONFIG_DIR:-#{pkgetc}}"
    pkgetc.mkpath
  end

  def caveats
    "Default config_folder: #{pkgetc}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gyb --short-version")

    (testpath/"backup/test.eml").write <<~EOS
      From: brew@example.com
      To: test@example.com
      Subject: Homebrew test
      Date: Wed, 30 Dec 2026 00:00:00 +0000
      Message-ID: <test@example.com>

      Hello from Homebrew
    EOS
    system bin/"gyb", "reindex", "--folder", "backup", "--no-update-check"
    system bin/"gyb", "export-mbox", "--folder", "backup", "--output", "test.mbox", "--no-update-check"
    assert_match "Hello from Homebrew", (testpath/"test.mbox").read
  end
end
