class Fastnetmon < Formula
  desc "DDoS detection tool with sFlow, Netflow, IPFIX and port mirror support"
  homepage "https://github.com/pavel-odintsov/fastnetmon/"
  url "https://github.com/pavel-odintsov/fastnetmon/archive/refs/tags/v1.2.10.tar.gz"
  sha256 "3497d711b5263183b112c5f99e0badab0d57ae5cef229e2c50fbb631f2abf167"
  license "GPL-2.0-only"
  revision 1

  bottle do
    manifest_sha256 "9d0f0513cabd8f0e285af00c9951cea044aefa8cce802b9eb1a681e516151cf9"
    sha256 cellar: :any, arm64_golden_gate: "4f8056c3ebe08764afcbbc10ed43171a6d303ef012f98ad2742660b8625b58aa"
    sha256 cellar: :any, arm64_tahoe:       "615e72898811709972c03868d9ab1cd8953e7bc7559dbd901797bb326b844b90"
    sha256 cellar: :any, arm64_sequoia:     "e0a8973175200071f08712dbcfb77cbbdcbd651693c0468ef33d1fed9be8004c"
    sha256               arm64_linux:       "9ac2d78018d39c9572f3ec70957dcba9d1ca48cb3c0c61cc8419292e04826007"
    sha256               x86_64_linux:      "90095ed883e8c0fa24e2561e917d36ba8a029270596deeb56142999a8e05b00c"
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
