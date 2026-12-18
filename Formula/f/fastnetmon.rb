class Fastnetmon < Formula
  desc "DDoS detection tool with sFlow, Netflow, IPFIX and port mirror support"
  homepage "https://github.com/pavel-odintsov/fastnetmon/"
  url "https://github.com/pavel-odintsov/fastnetmon/archive/refs/tags/v1.2.10.tar.gz"
  sha256 "3497d711b5263183b112c5f99e0badab0d57ae5cef229e2c50fbb631f2abf167"
  license "GPL-2.0-only"
  revision 1

  bottle do
    manifest_sha256 "228dd352935ce270f77a5c519d69eee47d797a1de6d1724afeae5d277ee69800"
    sha256 cellar: :any, arm64_golden_gate: "857f6cc28321d04f4ea97b079b507455186005695808eecdaa020ae6eeb28a2d"
    sha256 cellar: :any, arm64_tahoe:       "92f7195fffd740e0d1d8e84f87b82f82a18c44ca779d287f0b9012d4cb25208b"
    sha256 cellar: :any, arm64_sequoia:     "5245d9b58be228da3cd4c18131d7d3cbc6c0790f2e98b5798017143c426b6323"
    sha256               arm64_linux:       "fcf8229f6acb7cd844edb01f1a0e4db507b738cd7f5465b7b54081c9b6e7bf83"
    sha256               x86_64_linux:      "bd0af3bb118521ee65fc86fd673514212e715176c2fa7b285c0b592b6a793c4b"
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
