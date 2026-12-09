class Fastnetmon < Formula
  desc "DDoS detection tool with sFlow, Netflow, IPFIX and port mirror support"
  homepage "https://github.com/pavel-odintsov/fastnetmon/"
  url "https://github.com/pavel-odintsov/fastnetmon/archive/refs/tags/v1.2.9.tar.gz"
  sha256 "5ecc10791af04fc1fd720a9a113060668426aa798d5b6c3921364213a31a5e9b"
  license "GPL-2.0-only"
  revision 16

  bottle do
    manifest_sha256 "7bb08939dd6d37be9eedfa1a5637d3750979be009c29151bfbd57c83c5a5b16e"
    sha256 cellar: :any, arm64_golden_gate: "5171a0aea5cad33ed596bbad8ced72a1bef6c8c37c5a4b0db22ea77f7e2af5b0"
    sha256 cellar: :any, arm64_tahoe:       "79af6b5aefdca3a2e0534a1300ab49a1ef358241f2910ba79cc711c69e6f3b3a"
    sha256 cellar: :any, arm64_sequoia:     "bf165844099701863ebad9daa20830d05983cc68d74e30cddd59f089f46eab5a"
    sha256               arm64_linux:       "8065df4008949729e7a027b9d390c4ca879143a4b584ee056cacdcb7d5d9abb5"
    sha256               x86_64_linux:      "3e66702b8df660fe83e4ea7c8c6bfce09b4862e2bfb68d16dc462db501557d70"
  end

  depends_on "cmake" => :build
  depends_on "abseil"
  depends_on "boost"
  depends_on "capnp"
  depends_on "grpc"
  depends_on "hiredis"
  depends_on "log4cpp"
  depends_on "mongo-c-driver"
  depends_on "openssl@4"
  depends_on "protobuf"

  uses_from_macos "libpcap"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "elfutils"
    depends_on "libbpf"
  end

  allow_network_access! :test

  def install
    system "cmake", "-S", "src", "-B", "build",
                    "-DCMAKE_CXX_STANDARD=20",
                    "-DLINK_WITH_ABSL=ON",
                    "-DSET_ABSOLUTE_INSTALL_PATH=OFF",
                    "-DBSON_DEFAULT_IMPORTED_LIBRARY_TYPE=SHARED",
                    "-DMONGOC_DEFAULT_IMPORTED_LIBRARY_TYPE=SHARED",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  service do
    run [
      opt_sbin/"fastnetmon",
      "--configuration_file",
      etc/"fastnetmon.conf",
      "--log_to_console",
      "--disable_pid_logic",
    ]
    keep_alive false
    working_dir HOMEBREW_PREFIX
    log_path var/"log/fastnetmon.log"
    error_log_path var/"log/fastnetmon.log"
  end

  test do
    cp etc/"fastnetmon.conf", testpath
    inreplace "fastnetmon.conf", %r{/tmp/(fastnetmon(?:_ipv6)?\.dat)}, testpath/"\\1"

    with_test_process(sbin/"fastnetmon", "--configuration_file", testpath/"fastnetmon.conf", "--log_to_console") do
      sleep 60
      assert_path_exists testpath/"fastnetmon.dat"
      assert_path_exists testpath/"fastnetmon_ipv6.dat"
      assert_match "Incoming traffic", (testpath/"fastnetmon.dat").read
      assert_match "Incoming traffic", (testpath/"fastnetmon_ipv6.dat").read
    end
  end
end
