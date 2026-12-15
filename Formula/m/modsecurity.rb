class Modsecurity < Formula
  desc "Libmodsecurity is one component of the ModSecurity v3 project"
  homepage "https://github.com/owasp-modsecurity/ModSecurity"
  url "https://github.com/owasp-modsecurity/ModSecurity/releases/download/v3.0.18/modsecurity-v3.0.18.tar.gz"
  sha256 "971e764a456c5b8da431026cfc7bd879d972e25d446e199920722433bdf3f920"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "cd47367e0e1698fb818178a4fedb787fe3434b4b57f9fca24d30c8bdec705efc"
    sha256 cellar: :any, arm64_golden_gate: "1aa3efaf5cfa776c6bb3418f17e5d66b56d5faa77a0cdcdc1e03eb8035fda586"
    sha256 cellar: :any, arm64_tahoe:       "0d7957ce27f099b5f898e2da126a652cedb38bd05c5d00f2c9e4fa8404246084"
    sha256 cellar: :any, arm64_sequoia:     "bbefd027a6fdc4a3b7445767121ad9defb8bd9ba02f362b9e3c3ad51c6175110"
    sha256 cellar: :any, arm64_linux:       "4e9bc6b9d6e670a9ff30a3ecea93575c1d1bca3a2cdcdb330a101efcfe4b00c2"
    sha256 cellar: :any, x86_64_linux:      "008670d4ee19c31bf44f96f1100d3870ebe83af87931c08ce8f594d5b658d062"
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
