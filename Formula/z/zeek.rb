class Zeek < Formula
  desc "Network security monitor"
  homepage "https://zeek.org/"
  url "https://github.com/zeek/zeek/releases/download/v9.0.2/zeek-9.0.2.tar.gz"
  sha256 "6436585307912d539ebc57b6bc78e579bc8c5bbed189b56c87ad8f24010a316a"
  license "BSD-3-Clause"
  head "https://github.com/zeek/zeek.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "2ff77fd0a7f7afa2cdbadefb0058814776e0c24dc2b40d8006b6688a670902a0"
    sha256 arm64_golden_gate: "4a7eece6ffe2a9546e1552f41f33b14ae8c09b89e53de9a0272a53f906130257"
    sha256 arm64_tahoe:       "d18b0b58484e4bc61862f454dac01a0b9201866d6ba90d4a64b2f1511a6d5223"
    sha256 arm64_sequoia:     "f229e369275f6948c220e9bad134672dbee8d7d7307dacc066d557da4d7e702d"
    sha256 arm64_linux:       "88db8d6c20aa491fc4b04502fd44cc3a9c262e04893f5287c80802e0ac9fbc7a"
    sha256 x86_64_linux:      "f8dd882db3e3a2fa3cf1f4887c7a56cbb2fe6428a02892f4a7fefdfedd29b567"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "flex" => :build
  depends_on "swig" => :build
  depends_on "c-ares"
  depends_on "libmaxminddb"
  depends_on "libuv"
  depends_on "node"
  depends_on "openssl@4"
  depends_on "python@3.15"
  depends_on "zeromq"

  uses_from_macos "krb5"
  uses_from_macos "libpcap"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove SDK paths from zeek-config. This breaks usage with other SDKs.
    # https://github.com/Homebrew/homebrew-core/pull/74932
    inreplace "cmake_templates/zeek-config.in" do |s|
      s.gsub! "@ZEEK_CONFIG_PCAP_INCLUDE_DIR@", ""
      s.gsub! "@ZEEK_CONFIG_ZLIB_INCLUDE_DIR@", ""
    end

    # Avoid references to the Homebrew shims directory
    inreplace "auxil/spicy/hilti/toolchain/src/config.cc.in", "${CMAKE_CXX_COMPILER}", ENV.cxx

    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      -DBROKER_DISABLE_TESTS=on
      -DINSTALL_AUX_TOOLS=on
      -DINSTALL_ZEEKCTL=on
      -DUSE_GEOIP=on
      -DCARES_ROOT_DIR=#{formula_opt_prefix("c-ares")}
      -DCARES_LIBRARIES=#{formula_opt_lib("c-ares")}/#{shared_library("libcares")}
      -DLibMMDB_LIBRARY=#{formula_opt_lib("libmaxminddb")}/#{shared_library("libmaxminddb")}
      -DOPENSSL_ROOT_DIR=#{openssl_prefix}
      -DPYTHON_EXECUTABLE=#{python3}
      -DZEEK_ETC_INSTALL_DIR=#{etc}
      -DZEEK_LOCAL_STATE_DIR=#{var}
      -DDISABLE_JAVASCRIPT=off
      -DNODEJS_ROOT_DIR=#{formula_opt_prefix("node")}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match "version #{version}", shell_output("#{bin}/zeek --version")
    assert_match "ARP packet analyzer", shell_output("#{bin}/zeek --print-plugins")
    system bin/"zeek", "-C", "-r", test_fixtures("test.pcap")
    assert_path_exists testpath/"conn.log"
    refute_empty (testpath/"conn.log").read
    assert_path_exists testpath/"http.log"
    refute_empty (testpath/"http.log").read
    # For bottling MacOS SDK paths must not be part of the public include directories, see zeek/zeek#1468.
    refute_includes shell_output("#{bin}/zeek-config --include_dir").chomp, "MacOSX"
  end
end
