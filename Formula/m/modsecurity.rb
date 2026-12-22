class Modsecurity < Formula
  desc "Libmodsecurity is one component of the ModSecurity v3 project"
  homepage "https://github.com/owasp-modsecurity/ModSecurity"
  url "https://github.com/owasp-modsecurity/ModSecurity/releases/download/v3.0.19/modsecurity-v3.0.19.tar.gz"
  sha256 "4e8f62b55980e8fc922750878105be7720a8f3286faafa57a2bf8c3f5a68dc81"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "cfdc07a1c4101ba03cca8ac9f82d7c12caba53e1165c5cf918a78b5477d11a5f"
    sha256 cellar: :any, arm64_golden_gate: "ceb1a76302a747fff10642cc3a53533e741c0c2eff035c7660f6a3a7b9f1c150"
    sha256 cellar: :any, arm64_tahoe:       "5b15598d8dd83f3262112eaf43df3711311e187b7f24707da9f6381c3b660bc6"
    sha256 cellar: :any, arm64_sequoia:     "220b99fa566e0e381a7d5f8bc348d444535062119e3d53c494deca463335e3c0"
    sha256 cellar: :any, arm64_linux:       "74b90cfdf3c38a6734abfb6b53c3b3d320a1757f105f3d5d778c6c37974642e3"
    sha256 cellar: :any, x86_64_linux:      "b5356fd48ea8967d9fa5117b27b9f4ff4d1af6d897dbc4a1fc9f06adb17e983e"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libmaxminddb"
  depends_on "lua"
  depends_on "pcre2"
  depends_on "yajl"

  uses_from_macos "curl", since: :monterey
  uses_from_macos "libxml2"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"

    libxml2 = OS.mac? ? "#{MacOS.sdk_path}/usr" : formula_opt_prefix("libxml2")

    args = [
      "--disable-debug-logs",
      "--disable-doxygen-html",
      "--disable-examples",
      "--disable-silent-rules",
      "--with-libxml=#{libxml2}",
      "--with-lua=#{formula_opt_prefix("lua")}",
      "--with-pcre2=#{formula_opt_prefix("pcre2")}",
      "--with-yajl=#{formula_opt_prefix("yajl")}",
      "--without-geoip",
    ]

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    output = shell_output("#{bin}/modsec-rules-check \"SecAuditEngine RelevantOnly\"")
    assert_match("Test ok", output)
  end
end
