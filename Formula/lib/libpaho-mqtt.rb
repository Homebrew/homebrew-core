class LibpahoMqtt < Formula
  desc "Eclipse Paho C client library for MQTT"
  homepage "https://eclipse-paho.github.io/paho.mqtt.c/MQTTClient/html/"
  url "https://github.com/eclipse-paho/paho.mqtt.c/archive/refs/tags/v1.3.17.tar.gz"
  sha256 "514d7a689ff22b2c026d404af10d49dfad27886a00c77b024eab2c0b7f89a65d"
  license "EPL-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "af18a58f25ac0a64aa817a41d6a74c6dc5dcab5fed73b97717e84f374c3744fe"
    sha256 cellar: :any, arm64_golden_gate: "bce3ec37192e3600d60cbe8d70c051d939e7791b37c68eb363f140535c339f1d"
    sha256 cellar: :any, arm64_tahoe:       "6ee582cd637d6b5756dd2227c476ace17980adf495a15f0d52b2c43b410faf2e"
    sha256 cellar: :any, arm64_sequoia:     "5dbf09e4e6c85c86d0270b71e5b434f6afadeeac95cc9e1f5f5be72cf6cfeef6"
    sha256 cellar: :any, arm64_linux:       "b3ad2a6bb1de674dcac0e90299867dddd52da74a43af80dda20ed5df4793cbac"
    sha256 cellar: :any, x86_64_linux:      "84489d9e6cff6053f951592e11c743a90146bcb222c158f5a2acc596bfa0b68e"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DPAHO_WITH_SSL=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>
      #include <MQTTClient.h>

      int main(int argc, char* argv[]) {
          MQTTClient client;
          MQTTClient_connectOptions conn_opts = MQTTClient_connectOptions_initializer;

          return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lpaho-mqtt3a", "-o", "test"
    system "./test"
  end
end
