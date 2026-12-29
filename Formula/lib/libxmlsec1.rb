class Libxmlsec1 < Formula
  desc "XML security library"
  homepage "https://www.aleksey.com/xmlsec/"
  url "https://github.com/lsh123/xmlsec/releases/download/1.3.14/xmlsec1-1.3.14.tar.gz"
  mirror "https://www.aleksey.com/xmlsec/download/xmlsec1-1.3.14.tar.gz"
  sha256 "ba4c9c1271ba746582a5b823bdaca31d423a4200489fc452acfd52f3d5073612"
  license "MIT"
  compatibility_version 6

  # Checking the first-party download page persistently fails in the autobump
  # environment, so we check GitHub releases as a workaround.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fdbf9aed8c6c392bcb6937350c786c68e890c4d793622b915dae1b8ced9c6782"
    sha256 cellar: :any, arm64_golden_gate: "dbbe37337a128e437235e033ac740f03141e72cf1e940cf354ae05e6f9ebeb87"
    sha256 cellar: :any, arm64_tahoe:       "716a49541621892f377d7762bfea9e2ed2542a0f3a51aef04ce95104d02d8792"
    sha256 cellar: :any, arm64_sequoia:     "19e30ad107097e1f018bb1f821534ea0081975d09d827ed3f73e07deb87ca7f1"
    sha256 cellar: :any, arm64_linux:       "73190d0428784d0fd69c395b4dbde7891e342c46f94eda0e4f5dd48bb4c211b1"
    sha256 cellar: :any, x86_64_linux:      "6744a73858ebed6973f6f1bb381c866e8132eb1272096f6aa06d129c3b20655f"
  end

  depends_on "pkgconf" => :build
  depends_on "gnutls" # Yes, it wants both ssl/tls variations
  depends_on "libxml2"
  depends_on "openssl@4"

  uses_from_macos "libxslt"

  deny_network_access!

  def install
    openssl_prefix = dep("openssl").opt_prefix
    # `lasso` needs DES
    args = %W[
      --disable-apps-crypto-dl
      --disable-crypto-dl
      --disable-mscrypto
      --disable-mscng
      --enable-des
      --without-nss
      --without-nspr
      --with-openssl=#{openssl_prefix}
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"xmlsec1", "--version"
    system bin/"xmlsec1-config", "--version"
  end
end
