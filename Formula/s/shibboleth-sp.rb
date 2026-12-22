class ShibbolethSp < Formula
  desc "Shibboleth Service Provider agent for Apache"
  homepage "https://wiki.shibboleth.net/confluence/display/SHIB2"
  url "https://shibboleth.net/downloads/service-provider/4.0.0/shibboleth-sp-4.0.0.tar.bz2"
  sha256 "a60746ebacdc3bae963be4a4285e365cd16b53451693e86d670a697c068483ee"
  license "Apache-2.0"

  livecheck do
    url "https://shibboleth.net/downloads/service-provider/latest/"
    regex(/href=.*?shibboleth-sp[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "dea9109915add8cb371f5cf5cdbd7df65eb73b63782709600e49834473dc40dc"
    sha256 arm64_golden_gate: "fd14038b78affd239e7e6d720727047bc982a9ce74690aaa32915aad140f34f5"
    sha256 arm64_tahoe:       "fac796c36c6d379b56d3471d9f55b6a7b814b05898d2f5eefd097d4a6072429b"
    sha256 arm64_sequoia:     "ee854568b66e2f4397874b6cd989cbeb728d04644f156696541812a59bfcd3f1"
    sha256 arm64_linux:       "25a871ea05ce53796dbbc62ab30a785a7cb458b3a31319d5030449ab7806e749"
    sha256 x86_64_linux:      "d0494eab08da0b0701e92287dd823275af6273351a035706f82d869276f4194d"
  end

  depends_on "pkgconf" => :build

  depends_on "apr"
  depends_on "apr-util"
  depends_on "boost"
  depends_on "httpd"

  uses_from_macos "curl"

  deny_network_access!

  def install
    args = %W[
      --disable-silent-rules
      --localstatedir=#{var}
      --sysconfdir=#{etc}
      --enable-apache-24
      --with-apxs24=#{formula_opt_bin("httpd")}/apxs
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"httpd.conf").write <<~EOS
      ErrorLog "#{testpath}/error.log"
      LoadModule mpm_prefork_module #{formula_opt_lib("httpd")}/httpd/modules/mod_mpm_prefork.so
      LoadModule shib_module #{lib}/shibboleth-sp/mod_shib4.so
      ShibCompatValidUser Off
    EOS
    output = shell_output("#{formula_opt_bin("httpd")}/httpd -M -f #{testpath}/httpd.conf 2>&1")
    assert_match "shib_module (shared)", output
  end
end
