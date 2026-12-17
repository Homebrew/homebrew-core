class Metaproxy < Formula
  desc "Z39.50 proxy and router utilizing Yaz toolkit"
  homepage "https://www.indexdata.com/resources/software/metaproxy/"
  url "https://ftp.indexdata.com/pub/metaproxy/metaproxy-2.0.1.tar.gz"
  sha256 "788e61cbada08b08de1876079dda05edf310c1070f15cf07ca451e6bdb02f999"
  license "GPL-2.0-or-later"

  # The homepage doesn't link to the latest source file, so we have to check
  # the directory listing page directly.
  livecheck do
    url "https://ftp.indexdata.com/pub/metaproxy/"
    regex(/href=.*?metaproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9ca1e3d2a6c157f070ca67114d3358aaf877d1e3c825659c43fea95991dafd58"
    sha256 cellar: :any, arm64_golden_gate: "8fdb1751af071772deb1a253d6878b4509413d76b3e34a3a573147f3801ec4cb"
    sha256 cellar: :any, arm64_tahoe:       "e6c01f03a1891bab0fad854b06b745b41c234df432c239a8a35f12f57f6cc293"
    sha256 cellar: :any, arm64_sequoia:     "71d76b643c07d85ae35e85baf84b69a1ce90c66a48528e0300393d71b2837db3"
    sha256 cellar: :any, arm64_linux:       "b6c3c17c88fe388a3d88c476b8c6e47c7fbbb28284c468897284e1d6ac1041a7"
    sha256 cellar: :any, x86_64_linux:      "27fcd769dd856fb267d22d1625028c60654bd63f34ebe047e99e934b3f3d172a"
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
