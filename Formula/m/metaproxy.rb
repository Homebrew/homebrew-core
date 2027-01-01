class Metaproxy < Formula
  desc "Z39.50 proxy and router utilizing Yaz toolkit"
  homepage "https://www.indexdata.com/resources/software/metaproxy/"
  url "https://ftp.indexdata.com/pub/metaproxy/metaproxy-2.0.2.tar.gz"
  sha256 "f1f43ddfa76d548fa877ea2f95ff3bf477c3233500481492ed7351cd81f7da1a"
  license "GPL-2.0-or-later"
  revision 1

  # The homepage doesn't link to the latest source file, so we have to check
  # the directory listing page directly.
  livecheck do
    url "https://ftp.indexdata.com/pub/metaproxy/"
    regex(/href=.*?metaproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "e8fcd67ad37798596fcbab341d2c04d61918158d889fac31ccb15cc6d6f83b9e"
    sha256 cellar: :any, arm64_golden_gate: "a51b2ac12e32eb25f7093fa94e3bcd91c7ac81ffba1d0a30203b2b628a6e8c18"
    sha256 cellar: :any, arm64_tahoe:       "1a0e5a8e7fbf220dcdeb68298ba80d9059c142e8990e5c4983dc205c4685454e"
    sha256 cellar: :any, arm64_sequoia:     "25db3b196ff8281e9b9fed9de019bc73107a9f2ddf42fd02c3a95d2becca74f1"
    sha256 cellar: :any, arm64_linux:       "b8975f7b0df774cef0f6aab556574f5bf0665f77f7cf07dfe328904ce6544ba0"
    sha256 cellar: :any, x86_64_linux:      "9a6de64d45062709986571768813c990b097a184d0ac216d7e3002c89093d426"
  end

  depends_on "pkgconf" => :build

  depends_on "boost"
  depends_on "yaz"
  depends_on "yazpp"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  deny_network_access!

  def install
    # Match C++ standard in boost to avoid undefined symbols at runtime
    # Ref: https://github.com/boostorg/regex/issues/150
    ENV.append "CXXFLAGS", "-std=c++14"

    system "./configure", *std_configure_args
    system "make", "install"
  end

  # Test by making metaproxy test a trivial configuration file (etc/config0.xml).
  test do
    (testpath/"test-config.xml").write <<~XML
      <?xml version="1.0"?>
      <metaproxy xmlns="http://indexdata.com/metaproxy" version="1.0">
        <start route="start"/>
        <filters>
          <filter id="frontend" type="frontend_net">
            <port max_recv_bytes="1000000">@:9070</port>
            <message>FN</message>
            <stat-req>/fn_stat</stat-req>
          </filter>
        </filters>
        <routes>
          <route id="start">
            <filter refid="frontend"/>
            <filter type="log"><category access="false" line="true" apdu="true" /></filter>
            <filter type="backend_test"/>
            <filter type="bounce"/>
          </route>
        </routes>
      </metaproxy>
    XML

    system bin/"metaproxy", "-t", "--config", testpath/"test-config.xml"
  end
end
