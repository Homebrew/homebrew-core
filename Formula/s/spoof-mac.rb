class SpoofMac < Formula
  include Language::Python::Virtualenv

  desc "Spoof your MAC address in macOS"
  homepage "https://feross.org/spoofmac/"
  url "https://files.pythonhosted.org/packages/9c/59/cc52a4c5d97b01fac7ff048353f8dc96f217eadc79022f78455e85144028/SpoofMAC-2.1.1.tar.gz"
  sha256 "48426efe033a148534e1d4dc224c4f1b1d22299c286df963c0b56ade4c7dc297"
  license "MIT"
  revision 5
  head "https://github.com/feross/SpoofMAC.git", branch: "master"

  bottle do
    rebuild 3
    manifest_sha256 "819c3ae1938f0f3b11cf7d14feea47364c40395101f385da5bac24c98451cf00"
    sha256 cellar: :any_skip_relocation, all: "1ec7bdf0400b71026e91cf744f9cfc9ecfc278755a7fb0392826a10eb9f64716"
  end

  depends_on "python@3.15"

  on_linux do
    depends_on "net-tools"
  end

  resource "docopt" do
    url "https://files.pythonhosted.org/packages/a2/55/8f8cab2afd404cf578136ef2cc5dfb50baa1761b68c9da1fb1e4eed343c9/docopt-0.6.2.tar.gz"
    sha256 "49b3a825280bd66b3aa83585ef59c4a8c82f2c8a522dbe754a8bc8d08c85c491"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  def caveats
    <<~EOS
      Although spoof-mac can run without root, you must be root to change the MAC.

      The launchdaemon is set to randomize en0.
      You can find the interfaces available by running:
          "spoof-mac list"

      If you wish to change interface randomized at startup change the plist line:
          <string>en0</string>
      to e.g.:
          <string>en1</string>
    EOS
  end

  service do
    run [opt_bin/"spoof-mac", "randomize", "en0"]
    require_root true
    log_path File::NULL
    error_log_path File::NULL
  end

  test do
    system bin/"spoof-mac", "list", "--wifi"
  end
end
