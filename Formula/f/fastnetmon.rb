class Fastnetmon < Formula
  desc "DDoS detection tool with sFlow, Netflow, IPFIX and port mirror support"
  homepage "https://github.com/pavel-odintsov/fastnetmon/"
  url "https://github.com/pavel-odintsov/fastnetmon/archive/refs/tags/v1.2.9.tar.gz"
  sha256 "5ecc10791af04fc1fd720a9a113060668426aa798d5b6c3921364213a31a5e9b"
  license "GPL-2.0-only"
  revision 19

  bottle do
    manifest_sha256 "b8d24e559d440e166a5defcb6dd78cfe4f4fd6287384bfccbafec3ce0890b3c9"
    sha256 cellar: :any, arm64_golden_gate: "a8d17fac7f760bc6abba80bd2b8243e6a60fcec3f4c95fbf518a465ec5c418ad"
    sha256 cellar: :any, arm64_tahoe:       "4daa683a17c3b52d3967982a0ef6f92e39b246a519f935623f101b40cee27c6e"
    sha256 cellar: :any, arm64_sequoia:     "a7f012fa0ac4b18f019179d1311f4c30b1089c50ba3c4a45fa47e4232f0d632b"
    sha256               arm64_linux:       "0c7cb1fa69cc3444bfe0d4b2cdd2bc721b342f2c23a05f298d776f292ab7b60d"
    sha256               x86_64_linux:      "d382eba5999e634fab0294f70ed6c944f1c58031337077b8d73f8bbd15fff032"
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
