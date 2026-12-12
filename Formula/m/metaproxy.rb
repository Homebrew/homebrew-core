class Metaproxy < Formula
  desc "Z39.50 proxy and router utilizing Yaz toolkit"
  homepage "https://www.indexdata.com/resources/software/metaproxy/"
  url "https://ftp.indexdata.com/pub/metaproxy/metaproxy-2.0.0.tar.gz"
  sha256 "b66dbec913c48caeb78efed1de34376df775d2518be600c344bc71565d84ed8f"
  license "GPL-2.0-or-later"
  revision 1

  # The homepage doesn't link to the latest source file, so we have to check
  # the directory listing page directly.
  livecheck do
    url "https://ftp.indexdata.com/pub/metaproxy/"
    regex(/href=.*?metaproxy[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6a6d300eded8b0c868280a60bd382e4b98980340852f36d9459f55faa9336e20"
    sha256 cellar: :any, arm64_golden_gate: "451d70d0004ff35e4308dd9eeb2f948338bb47315676100382477b62a7309c23"
    sha256 cellar: :any, arm64_tahoe:       "1dde3b7f8dbb572682d1ad358edd8cd0e86443568a6fa2a9507eea87eec1ebe3"
    sha256 cellar: :any, arm64_sequoia:     "ee9236c1a3059dcbb60f17a6db94d2747cb99774843eb9bbd602db9c33a8cef6"
    sha256 cellar: :any, arm64_linux:       "53658923650b5aed7bcd1324005cd284b9479de5a8fbb4e84175daf888458f78"
    sha256 cellar: :any, x86_64_linux:      "cd30a50002bc1da22179e490deeaff1a73d280b7d70609ac45b6410910a794da"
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
