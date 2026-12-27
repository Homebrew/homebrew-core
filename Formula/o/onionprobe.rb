class Onionprobe < Formula
  include Language::Python::Virtualenv

  desc "Test and monitoring tool for Tor Onion Services"
  homepage "https://tpo.pages.torproject.net/onion-services/onionprobe/"
  url "https://files.pythonhosted.org/packages/7f/36/54f45f5b89cf4c26a040597d2eced86be6dd6e7167cc5b9cf51e18ea02bb/onionprobe-1.5.0.tar.gz"
  sha256 "3ec54986781d670afb59768cffaee6fc729199b3e40ca126dd96c2019258e550"
  license "GPL-3.0-or-later"
  head "https://gitlab.torproject.org/tpo/onion-services/onionprobe.git", branch: "main"

  bottle do
    manifest_sha256 "bb73eb907c17cab1f594e7b31d581b6e7f3aef4c7eb68bb590fe2bc410c762ed"
    sha256 cellar: :any, arm64_golden_gate: "d306c9a208103d8b0f62838ec8d4711824e8debd4dc19ccb7fb04db4ccd3ee16"
    sha256 cellar: :any, arm64_tahoe:       "190b0b158ed500648ebfae5bffc3eb7acf9b60e027809d9ea14a9c5e81da4100"
    sha256 cellar: :any, arm64_sequoia:     "b3b1a3e84d9c62739d3bcab59376fdeec550d497817882c20953fceefaa92dc3"
    sha256 cellar: :any, arm64_linux:       "bc52431cb1d7096cea6edea5a324a186e2ef5e6bea1bd9ba82ef934bbe3299ef"
    sha256 cellar: :any, x86_64_linux:      "b25f12306f0de110e0961be62f5cff4154aff67d5f3705cc77d38b0bd3d56263"
  end

  depends_on "certifi" => :no_linkage
  depends_on "cryptography" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"
  depends_on "tor"

  pypi_packages exclude_packages: %w[certifi cryptography]

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/7b/f2/49de8a3ad60ecb57466235a74f9446cf644604ae187b9d8bde736ba95a62/idna-3.21.tar.gz"
    sha256 "13c8b14853c5c336eaab526f3390817e9c8fcd8fa175abdd1a7480a5c94f99cb"
  end

  resource "prometheus-client" do
    url "https://files.pythonhosted.org/packages/52/73/f1334c29c2af4cd9dba6c7817e61b611bd0215e2eb5565c6064a4de18802/prometheus_client-0.26.0.tar.gz"
    sha256 "04a91bcf94e2cf74a44a1a874d651a2e853ed354b6e822f3b7487751465d5c2b"
  end

  resource "pysocks" do
    url "https://files.pythonhosted.org/packages/bd/11/293dd436aea955d45fc4e8a35b6ae7270f5b8e00b53cf6c024c83b657a11/PySocks-1.7.1.tar.gz"
    sha256 "3f8804571ebe159c380ac6de37643bb4685970655d3bba243530d6558b799aa0"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"
  end

  resource "stem" do
    url "https://files.pythonhosted.org/packages/94/c6/b2258155546f966744e78b9862f62bd2b8671b422bb9951a1330e4c8fd73/stem-1.8.2.tar.gz"
    sha256 "83fb19ffd4c9f82207c006051480389f80af221a7e4783000aedec4e384eb582"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  # TODO: Remove when descriptor retries preserve successful results, https://gitlab.torproject.org/tpo/onion-services/onionprobe/-/issues/117
  patch :DATA

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/onionprobe --version")

    output = shell_output("#{bin}/onionprobe -e 2gzyxa5ihm7nsggfxnu52rck2vv4rvmdlkiu3zzui5du4xyclen53wid.onion 2>&1")
    assert_match "Status code is 200", output
  end
end

__END__
--- a/packages/onionprobe/descriptor.py
+++ b/packages/onionprobe/descriptor.py
@@ -253,8 +253,8 @@
             self.set_metric('onion_service_descriptor_fetch_attempts',
                             attempt, labels)

-            # Return the inner layer or False
-            return inner
+        # Return the inner layer or False
+        return inner

     def hsdesc_event(
             self,
