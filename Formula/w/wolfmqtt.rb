class Wolfmqtt < Formula
  desc "Small, fast, portable MQTT client C implementation"
  homepage "https://www.wolfssl.com"
  url "https://github.com/wolfSSL/wolfMQTT/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "e6b940d5da7bf3fa05ce07d8a2b7ea8604d524b7633fef51159d895cc3b3a1c4"
  license "GPL-3.0-or-later"
  revision 1
  head "https://github.com/wolfSSL/wolfMQTT.git", branch: "master"

  bottle do
    manifest_sha256 "81c4b7a84b39cede7cd0f8102119c6b70feec2a7f3ca148bd75c1bdfed342270"
    sha256 cellar: :any, arm64_golden_gate: "e552e30726ca7705fbeea1c8de207e4ab340ac03c775ada0e3c6b6c43c7eff3a"
    sha256 cellar: :any, arm64_tahoe:       "2e7763234b7f3ad02ca959217f5014992e776b70da72cac7382a19c3af302f56"
    sha256 cellar: :any, arm64_sequoia:     "fc70a981df2f921110a92bcc1a24718a143da00f81700b712d52a239cb4074a4"
    sha256 cellar: :any, arm64_linux:       "aab833ff5200b97d07f9afd369e99ecab673039efdcb68c2cb5d265b8088f3d3"
    sha256 cellar: :any, x86_64_linux:      "e7f270cc725284f5e36f445ce4345f62761748ab301d0e62bb5370db3b3311f1"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "wolfssl"

  deny_network_access!

  def install
    args = %W[
      --disable-silent-rules
      --disable-dependency-tracking
      --infodir=#{info}
      --mandir=#{man}
      --prefix=#{prefix}
      --sysconfdir=#{etc}
      --enable-nonblock
      --enable-mt
      --enable-mqtt5
      --enable-propcb
      --enable-sn
    ]

    system "./autogen.sh"
    system "./configure", *args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <wolfmqtt/mqtt_client.h>
      int main() {
        MqttClient mqttClient;
        return 0;
      }
    CPP
    system ENV.cc, "test.cpp", "-L#{lib}", "-lwolfmqtt", "-o", "test"
    system "./test"
  end
end
