class Fastnetmon < Formula
  desc "DDoS detection tool with sFlow, Netflow, IPFIX and port mirror support"
  homepage "https://github.com/pavel-odintsov/fastnetmon/"
  url "https://github.com/pavel-odintsov/fastnetmon/archive/refs/tags/v1.2.10.tar.gz"
  sha256 "3497d711b5263183b112c5f99e0badab0d57ae5cef229e2c50fbb631f2abf167"
  license "GPL-2.0-only"
  revision 2

  bottle do
    manifest_sha256 "cb17587db00fc452f036ecf2104e34c719223a405e553ed6c7f299e8d8e53429"
    sha256 cellar: :any, arm64_golden_gate: "efb1fa291b0097214179928e74edca418c49ebeb2ce99da9a8cea9c280e138a3"
    sha256 cellar: :any, arm64_tahoe:       "1627793bc89d3cbcc56aacd2b04912ae5f68a3542e5b4e9bd68842072993f85b"
    sha256 cellar: :any, arm64_sequoia:     "2338d07ec86e531399aeb8c7aa93488716c2b799acfc5e0fff8cbf8458cdff98"
    sha256               arm64_linux:       "05b19d746f3a9e0775c113a9fee397811ccb4218c5d3207f7cbe72774038e9bc"
    sha256               x86_64_linux:      "19d6e4545e1f6936c66ee2be8b16ed25f29aaa500325e9def05ddb9704888078"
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
