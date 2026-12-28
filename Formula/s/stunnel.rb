class Stunnel < Formula
  desc "SSL tunneling program"
  homepage "https://www.stunnel.org/"
  url "https://www.stunnel.org/downloads/stunnel-5.83.tar.gz"
  sha256 "986a39247ba6531a2c5c460cd2f74beb15160e8f3ce452c37ba3622444701ff2"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://www.stunnel.org/downloads.html"
    regex(/href=.*?stunnel[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "aba8308df53c5e3db101b771a01d556cbce41d414f54881ddc1a593074297492"
    sha256 cellar: :any, arm64_golden_gate: "da881f54a0cc2d19e40588c903af610bad24b242f948b47ec44e01a0f172c948"
    sha256 cellar: :any, arm64_tahoe:       "c9c07a8cb75d2ec67ae6049186d7cde1e5f2049b48b797e5d760112a66b7e3c2"
    sha256 cellar: :any, arm64_sequoia:     "0f78f0903041df92f07562c23800d8e6f5eef2c5e6b33eee7918cb3850f4f79a"
    sha256 cellar: :any, arm64_linux:       "c77da62847ce87eeb232d506f1d9e0f54f957eab7cbe0c2c6563367339407b94"
    sha256 cellar: :any, x86_64_linux:      "58d6c8c216fa04f27544531909867a5de700846327dd700f502d518dee4cecc7"
  end

  depends_on "openssl@4"

  deny_network_access!

  def install
    openssl = dep("openssl")
    system "./configure", "--disable-libwrap",
                          "--disable-silent-rules",
                          "--disable-systemd",
                          "--sysconfdir=#{etc}",
                          "--localstatedir=#{var}",
                          "--mandir=#{man}",
                          "--with-ssl=#{openssl.opt_prefix}",
                          *std_configure_args
    system "make", "install"

    # This programmatically recreates pem creation used in the tools Makefile
    # which would usually require interactivity to resolve.
    cd "tools" do
      system "dd", "if=/dev/urandom", "of=stunnel.rnd", "bs=256", "count=1"
      system "#{openssl.opt_bin}/openssl", "req",
        "-new", "-x509",
        "-days", "365",
        "-rand", "stunnel.rnd",
        "-config", "openssl.cnf",
        "-out", "stunnel.pem",
        "-keyout", "stunnel.pem",
        "-sha256",
        "-subj", "/C=PL/ST=Mazovia Province/L=Warsaw/O=Stunnel Developers/OU=Provisional CA/CN=localhost/"
      chmod 0600, "stunnel.pem"
      (etc/"stunnel").install "stunnel.pem"
    end
  end

  def caveats
    <<~EOS
      A bogus SSL server certificate has been installed to:
        #{etc}/stunnel/stunnel.pem

      This certificate will be used by default unless a config file says otherwise!
      Stunnel will refuse to load the sample configuration file if left unedited.

      In your stunnel configuration, specify a SSL certificate with
      the "cert =" option for each service.

      To use Stunnel with Homebrew services, make sure to set "foreground = yes" in
      your Stunnel configuration.
    EOS
  end

  service do
    run [opt_bin/"stunnel"]
  end

  test do
    user = if OS.mac?
      "nobody"
    else
      ENV["USER"]
    end
    (testpath/"tstunnel.conf").write <<~CONF
      cert = #{etc}/stunnel/stunnel.pem

      setuid = #{user}
      setgid = #{user}

      [pop3s]
      accept  = 995
      connect = 110

      [imaps]
      accept  = 993
      connect = 143
    CONF

    assert_match "successful", pipe_output("#{bin}/stunnel #{testpath}/tstunnel.conf 2>&1")
  end
end
