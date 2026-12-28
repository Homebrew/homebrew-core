class Streamlink < Formula
  include Language::Python::Virtualenv

  desc "CLI for extracting streams from various websites to a video player"
  homepage "https://streamlink.github.io/"
  url "https://files.pythonhosted.org/packages/f8/ea/72f776ed43b2733684f6d885a82af436d1b6fa1704003f96dd8ffba969f0/streamlink-8.7.0.tar.gz"
  sha256 "7a73b70e5c5c5d2330e282df516fbc1c11e6bfa0c26db302ffba6a0eae326b45"
  license "BSD-2-Clause"
  head "https://github.com/streamlink/streamlink.git", branch: "master"

  bottle do
    manifest_sha256 "9b77b5ef0a6e5b4a8d969e4c9a6bce006c9ffd423f7956634f3516e15fdc8cce"
    sha256 cellar: :any, arm64_golden_gate: "93d25ff08f3e2d6fd46c68612205d2357aaf04a02b13acdaea1a02bf3198777f"
    sha256 cellar: :any, arm64_tahoe:       "fbb6ba30505c741a2a95172796b2fa71034fc3357c802eada00a9c49488cd500"
    sha256 cellar: :any, arm64_sequoia:     "46337dffcf2fbbdf0834fffad000b92d67d600597ab2e380b909bebec0da7f75"
    sha256 cellar: :any, arm64_linux:       "d73da9a08c769d896718c8046d84a5aafa50f1f928548995e0abb697ac3f4cc4"
    sha256 cellar: :any, x86_64_linux:      "dd068cb2d22ea4de476f4f65288d5879a1b8ea12297aef174bc0f71c3887910e"
  end

  depends_on "pkgconf" => :build
  depends_on "certifi" => :no_linkage
  depends_on "libxml2" # https://github.com/Homebrew/homebrew-core/issues/98468
  depends_on "python@3.15"

  uses_from_macos "libffi"
  uses_from_macos "libxslt"

  pypi_packages exclude_packages: "certifi"

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "isodate" do
    url "https://files.pythonhosted.org/packages/54/4d/e940025e2ce31a8ce1202635910747e5a87cc3a6a6bb2d00973375014749/isodate-0.7.2.tar.gz"
    sha256 "4cd1aa0f43ca76f4a6c6c0292a85f40b35ec2e43e315b59f06e6d32171a953e6"
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "outcome" do
    url "https://files.pythonhosted.org/packages/98/df/77698abfac98571e65ffeb0c1fba8ffd692ab8458d617a0eed7d9a8d38f2/outcome-1.3.0.post0.tar.gz"
    sha256 "9dcf02e65f2971b80047b377468e72a268e15c0af3cf1238e6ff14f7f91143b8"
  end

  resource "pycountry" do
    url "https://files.pythonhosted.org/packages/de/1d/061b9e7a48b85cfd69f33c33d2ef784a531c359399ad764243399673c8f5/pycountry-26.2.16.tar.gz"
    sha256 "5b6027d453fcd6060112b951dd010f01f168b51b4bf8a1f1fc8c95c8d94a0801"
  end

  resource "pycryptodome" do
    url "https://files.pythonhosted.org/packages/02/c9/53d756f9e9dfaf804354b7fe383fd6660701e0eebe47f2341dab1b7124db/pycryptodome-4.8.1.tar.gz"
    sha256 "693d42605003de166ce91f4b0eaf1d952a20e32f0c1f723e73913cc9b9410d3d"
  end

  resource "pysocks" do
    url "https://files.pythonhosted.org/packages/bd/11/293dd436aea955d45fc4e8a35b6ae7270f5b8e00b53cf6c024c83b657a11/PySocks-1.7.1.tar.gz"
    sha256 "3f8804571ebe159c380ac6de37643bb4685970655d3bba243530d6558b799aa0"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "sniffio" do
    url "https://files.pythonhosted.org/packages/a2/87/a6771e1546d97e7e041b6ae58d80074f81b7d5121207425c964ddf5cfdbd/sniffio-1.3.1.tar.gz"
    sha256 "f4324edc670a0f49750a81b895f35c3adb843cca46f0530f79fc1babb23789dc"
  end

  resource "sortedcontainers" do
    url "https://files.pythonhosted.org/packages/e8/c4/ba2f8066cceb6f23394729afe52f3bf7adec04bf9ed2c820b39e19299111/sortedcontainers-2.4.0.tar.gz"
    sha256 "25caa5a06cc30b6b83d11423433f65d1f9d76c4c6a0c90e3379eaa43b9bfdb88"
  end

  resource "trio" do
    url "https://files.pythonhosted.org/packages/9c/e2/1db4e79abb730bbf048c1024a622b0e1e895f5b0e18c59f3f6b3e4b296ef/trio-0.35.0.tar.gz"
    sha256 "7efb295c78a0ecd1235c5759e620b5da564ca80d2efcb0055423588547248b96"
  end

  resource "trio-websocket" do
    url "https://files.pythonhosted.org/packages/d1/3c/8b4358e81f2f2cfe71b66a267f023a91db20a817b9425dd964873796980a/trio_websocket-0.12.2.tar.gz"
    sha256 "22c72c436f3d1e264d0910a3951934798dcc5b00ae56fc4ee079d46c7cf20fae"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  resource "websocket-client" do
    url "https://files.pythonhosted.org/packages/d8/cb/a5abcc2891249f393827c650c6296660ce40374ac22d99ab9aea41f9d2a2/websocket_client-1.9.2.tar.gz"
    sha256 "0fcb57545848be86992e128218fd96dd87a6769ffdb1a968dff79632b85604d0"
  end

  resource "wsproto" do
    url "https://files.pythonhosted.org/packages/c7/79/12135bdf8b9c9367b8701c2c19a14c913c120b882d50b014ca0d38083c2c/wsproto-1.3.2.tar.gz"
    sha256 "b86885dcf294e15204919950f666e06ffc6c7c114ca900b060d6e16293528294"
  end

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources
  end

  test do
    video = "https://www.youtube.com/watch?v=IVdyt2pNxn8"
    output = shell_output("#{bin}/streamlink \"#{video}\" worst -o video.mp4", 1)
    assert_match(/Could not get video info|plugin does not support protected videos/, output)
  end
end
