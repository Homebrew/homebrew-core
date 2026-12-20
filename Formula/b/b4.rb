class B4 < Formula
  include Language::Python::Virtualenv

  desc "Tool to work with public-inbox and patch archives"
  homepage "https://b4.docs.kernel.org/en/latest/"
  url "https://files.pythonhosted.org/packages/3b/89/70da0dcb6a75833a388aeb15aef12d859950793f8ce68faff757df97d1e3/b4-0.16.0.tar.gz"
  sha256 "071823a1e904508a6fd9aaf8cc2f9a92697e1dfa270000b4d1130015b56f4137"
  license "GPL-2.0-or-later"
  revision 3

  bottle do
    manifest_sha256 "2e8ac844e9bf18704feae8950799372680a2a7770146fce10b581f9deb55c5aa"
    sha256 cellar: :any, arm64_golden_gate: "dd072156124bc9c700880f10eb01623d9cc9b3c040712ae113cb53e7eea36a58"
    sha256 cellar: :any, arm64_tahoe:       "c6853f7e1dd8a4ab8f80a129abdde3d4e0f6d1b6b4285d24d39adaa58e7a30cb"
    sha256 cellar: :any, arm64_sequoia:     "38cd88716b99493139c95595682ed5b4d1701e251cdb1f2acd7d25b1756122af"
    sha256 cellar: :any, arm64_linux:       "661b9bc7807292dcbbdf600ecd706a120a9006fee87b7310c1262f5d041fd12e"
    sha256 cellar: :any, x86_64_linux:      "8aa1956af8a553cbbb53909017493e898b654908384fd0bfbf6d0c4095b79ca2"
  end

  depends_on "rust" => :build # for `dnspython`
  depends_on "certifi" => :no_linkage
  depends_on "cffi" => :no_linkage
  depends_on "libsodium"
  depends_on "pygit2" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: %w[certifi cffi pygit2]

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "dkimpy" do
    url "https://files.pythonhosted.org/packages/f0/6f/84e91828186bbfcedd7f9385ef5e0d369632444195c20e08951b7ffe0481/dkimpy-1.1.8.tar.gz"
    sha256 "b5f60fb47bbf5d8d762f134bcea0c388eba6b498342a682a21f1686545094b77"
  end

  resource "dnspython" do
    url "https://files.pythonhosted.org/packages/76/49/900383b471c645a3c397f47b3211d1fcecb3a540c98f683494cdf86b33de/dnspython-2.9.2.tar.gz"
    sha256 "8d4d39a513e649d634004ce4d39ade2352efcea472a0247535a5c2d18a9d7ba9"
  end

  resource "ezgb" do
    url "https://files.pythonhosted.org/packages/0b/d4/74272fb38394eaecbaec1cfbb1e3c0a0197ff76f0665f19902591bd54e06/ezgb-0.2.2.tar.gz"
    sha256 "669867faf66875a4457dc18440c47462ec426b197bfab51e0bd294767bd2d094"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "liblore" do
    url "https://files.pythonhosted.org/packages/a7/cc/05c0b6d53b738398245b1a71d45a3fab95e2ddef2b0aa29406e81f6be16a/liblore-0.10.2.tar.gz"
    sha256 "33188d75228f78b8201232c5389c7c59fb5702df3cff1f4d6e2755790ad7ea66"
  end

  resource "patatt" do
    url "https://files.pythonhosted.org/packages/60/84/ce3398941bcb26a5ee12a066a5d2b052bf9211f713d98ed78573b5364fea/patatt-0.8.0.tar.gz"
    sha256 "c226b5e7e449a4981b827c48e2586a928fa45b690af19a3892b9279b334f2551"
  end

  resource "pynacl" do
    url "https://files.pythonhosted.org/packages/d9/9a/4019b524b03a13438637b11538c82781a5eda427394380381af8f04f467a/pynacl-1.6.2.tar.gz"
    sha256 "018494d6d696ae03c7e656e5e74cdfd8ea1326962cc401bcf018f1ed8436811c"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/b4 --version")

    assert_match "No thanks necessary.", shell_output("#{bin}/b4 ty 2>&1")
  end
end
