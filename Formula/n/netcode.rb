class Netcode < Formula
  desc "Secure client/server protocol for multiplayer games built on top of UDP"
  homepage "https://github.com/mas-bandwidth/netcode"
  url "https://github.com/mas-bandwidth/netcode/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "95d167676f50e647560a1589c67532729ef14f423a646b46bbf7b928230eb3c9"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "e726ce689e028c9deee3a5dc3a9d9d3d18d310f060b0b07c36cbe628b4fc4f53"
    sha256 cellar: :any, arm64_golden_gate: "83285a706f2f01fa1292d97dd29f6eec6ebc2c373c198c504f26969c3d512428"
    sha256 cellar: :any, arm64_tahoe:       "f49a8425e127db680feb1e487ab988966bae711d716605dcca58daf5318e0bac"
    sha256 cellar: :any, arm64_sequoia:     "ee6d79d599be0e4a42217d6a8ef4e17651fa6af4c2179c70ba7745fc1377df34"
    sha256 cellar: :any, arm64_linux:       "818bf0c17c9cabdc0543f6a6280557e141d6de1e96325bc84418a6c9bc868d12"
    sha256 cellar: :any, x86_64_linux:      "e6fd000c64b0cec91be7a73ccb91c73884022143b28c740f5c26d27684594740"
  end

  depends_on "cmake" => :build
  depends_on "libsodium"

  allow_network_access! :test

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DNETCODE_SYSTEM_SODIUM=ON",
                    "-DBUILD_SHARED_LIBS=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <netcode.h>

      int main(void) {
        if (netcode_init() != NETCODE_OK) return 1;
        struct netcode_address_t address;
        if (netcode_parse_address("127.0.0.1:40000", &address) != NETCODE_OK) return 1;
        if (address.port != 40000) return 1;
        struct netcode_server_config_t config;
        netcode_default_server_config(&config);
        struct netcode_server_t *server = netcode_server_create("127.0.0.1:40000", &config, 0.0);
        if (!server) return 1;
        netcode_server_start(server, 16);
        if (!netcode_server_running(server)) return 1;
        netcode_server_destroy(server);
        netcode_term();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lnetcode", "-o", "test"
    system "./test"
  end
end
