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
    manifest_sha256 "c39ae33cc7e25616e8e4a5b165f57f8c0bf673e85237b353b87d75f53863df99"
    sha256 arm64_golden_gate: "627edc5ffb14ff1ed7fb40ddabb89dd3bd738e906100f324dc9d1bd29d7b14ce"
    sha256 arm64_tahoe:       "01c638d28bd5fd7c4fe767d08c632388725e08135e45d8961a53fb2abd45619e"
    sha256 arm64_sequoia:     "c2f7d467ddafde78822df11df5d5bd96dbe8bed1988780bf9eacfe0299ca7f7e"
    sha256 arm64_linux:       "c01a94ac46504987e5a702c614c7c22436d16a300c033770c018ff19545773ab"
    sha256 x86_64_linux:      "5522fc097662d52bbb1714946e30652fdfe29b44211bdfb52227f0a1fa68c3df"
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
