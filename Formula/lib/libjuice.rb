class Libjuice < Formula
  desc "UDP Interactive Connectivity Establishment (ICE) library"
  homepage "https://github.com/paullouisageneau/libjuice"
  url "https://github.com/paullouisageneau/libjuice/archive/refs/tags/v1.7.6.tar.gz"
  sha256 "eeff67ebd5c163e219d93dc1957ec0c60bf9d9e3df5fcf4e7560fdd71d4db062"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "df71c2ca4aae9f465ba44f80515d00f65946726b2a02fc591d687f9b6fe4a29b"
    sha256 cellar: :any, arm64_golden_gate: "e47e5dab628f0d54965ebfd36cba37d0c801e5bd06641ca0cdca46be66170410"
    sha256 cellar: :any, arm64_tahoe:       "f100210f6f2731daaf987cd70218cd3f9fa25588cd503df4b3e7f27f264890ab"
    sha256 cellar: :any, arm64_sequoia:     "37ecdab16d2eda045c6e8b06ac3ddc257dd1491ed39eb029291cb0ddbaf20c81"
    sha256 cellar: :any, arm64_linux:       "910a9fc310b2b3d85b1b948ede42af1d125a79c8c9e800d329a2559796846ffe"
    sha256 cellar: :any, x86_64_linux:      "9cb92d9374c87df863b859dc4ff5f674c8fe68c78f5aba50257954ecb9e5f932"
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
