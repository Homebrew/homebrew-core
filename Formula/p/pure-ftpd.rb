class PureFtpd < Formula
  desc "Secure and efficient FTP server"
  homepage "https://www.pureftpd.org/"
  url "https://download.pureftpd.org/pub/pure-ftpd/releases/pure-ftpd-1.0.55.tar.gz"
  sha256 "a732d80ffd43826b39e6fee347ce3effc03f4add59a574a7eebd12dc520aaa27"
  license all_of: ["BSD-2-Clause", "BSD-3-Clause", "BSD-4-Clause", "ISC"]

  livecheck do
    url "https://download.pureftpd.org/pub/pure-ftpd/releases/"
    regex(/href=.*?pure-ftpd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "e483a013322606f6d7dc17a6b6361ace146ef1e8383c9333cbe03b849d401a7c"
    sha256 cellar: :any, arm64_golden_gate: "fa0a43f3c1faef6e336299cf440df5e5f728dd98b1d96b419d736f4d75f1daaa"
    sha256 cellar: :any, arm64_tahoe:       "c327899e249be556fd36ffe14da08a8e10060d6b7718f4bc1c3bd3226088d0f0"
    sha256 cellar: :any, arm64_sequoia:     "5b5c188fe9fdf9c28693ee4d4129e64e523aece982c576d9b256f545fb2b92e1"
    sha256 cellar: :any, arm64_linux:       "5f7f68d95d6db0f0d06713de190b4a2d784c614a716a8bdaa1bfa3dee6fa57d9"
    sha256 cellar: :any, x86_64_linux:      "4fd252e23fb16e8a3464bbe82fa91cb08f48643cc4261799e1b95b6fac86cd31"
  end

  depends_on "libsodium"
  depends_on "openssl@4"

  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    args = %W[
      --disable-dependency-tracking
      --prefix=#{prefix}
      --mandir=#{man}
      --sysconfdir=#{etc}
      --with-everything
      --with-pam
      --with-tls
      --with-bonjour
    ]

    system "./configure", *args
    system "make", "install"
  end

  service do
    run [opt_sbin/"pure-ftpd", "--chrooteveryone", "--createhomedir", "--allowdotfiles",
         "--login=puredb:#{etc}/pureftpd.pdb"]
    keep_alive true
    working_dir var
    log_path var/"log/pure-ftpd.log"
    error_log_path var/"log/pure-ftpd.log"
  end

  test do
    system bin/"pure-pw", "--help"
  end
end
