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
    manifest_sha256 "bec06986b4af15edf16afa6e3277240286a5b4cc2c82af0e48f4fa9d8671d454"
    sha256 cellar: :any, arm64_golden_gate: "7b7ffac27f4debb6ec058d8ccc61d926d31f91fea947288e0d52d88333c73181"
    sha256 cellar: :any, arm64_tahoe:       "8ac183c93dc78f2066868915f72f858db157008ce58d80b82d446b9938f0da3a"
    sha256 cellar: :any, arm64_sequoia:     "c51b6a1cc99a63089279a967cda7bcec632910dd1214ecc18fd0356e38b26dfd"
    sha256 cellar: :any, arm64_linux:       "3fe38cbfdcb23552df7f3747b62f53b6b801ca917aa321116ecc11b7e51c250a"
    sha256 cellar: :any, x86_64_linux:      "c30268d5d2aedd798c9d03d8aa283d602ac8ea04ffe08c9da20a7683b04bef1e"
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
