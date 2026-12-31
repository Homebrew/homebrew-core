class Libjuice < Formula
  desc "UDP Interactive Connectivity Establishment (ICE) library"
  homepage "https://github.com/paullouisageneau/libjuice"
  url "https://github.com/paullouisageneau/libjuice/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "dd14e73b6d308d9101e56c5cea7444f8b002621a28465faa5c14d09ae0c4351a"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "b6961dde8da1decf5e5870b1d96ec4177b18f6a67688d42df7e77126869d2590"
    sha256 cellar: :any, arm64_golden_gate: "bed501fa757fc0a1e9adcaf619596c88ee500a53d7f9fe43d09e4f4b3de04977"
    sha256 cellar: :any, arm64_tahoe:       "04558aefa5cda5fe104e0af1753a03f810f4424d0c66fdc500790d6f1a442014"
    sha256 cellar: :any, arm64_sequoia:     "2a116c1b3653eb69d920a3634b5a4457abd7293285b482103fb513f91b7b0f4d"
    sha256 cellar: :any, arm64_linux:       "1e7c242857567dafbdc1443c6bc3847c0505457b6dc7b5400a6d1cc19f107d9c"
    sha256 cellar: :any, x86_64_linux:      "e5049003cc6914d18bc1c2938fb506faf3bfbee9a6ac17956eec7eba6cb10855"
  end

  depends_on "cmake" => :build

  deny_network_access!
  def install
    system "cmake", "-S", ".", "-B", "build", "-DNO_TESTS=1", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <string.h>
      #include "juice/juice.h"

      int main() {
          juice_config_t config;
          memset(&config, 0, sizeof(config));

          config.stun_server_host = "stun.l.google.com";
          config.stun_server_port = 19302;
          config.turn_servers = NULL;
          config.turn_servers_count = 0;
          config.user_ptr = NULL;
          config.cb_state_changed = NULL;
          config.cb_candidate = NULL;
          config.cb_gathering_done = NULL;
          config.cb_recv = NULL;

          juice_agent_t *agent = juice_create(&config);
          if (agent == NULL)
              return 1;
          printf("Successfully created a juice agent\\n");

          juice_destroy(agent);
          printf("Successfully destroyed the juice agent\\n");

          return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-ljuice", "-o", "test"
    system "./test"
  end
end
