class Netdata < Formula
  desc "Diagnose infrastructure problems with metrics, visualizations & alarms"
  homepage "https://www.netdata.cloud/"
  url "https://github.com/netdata/netdata/releases/download/v2.13.1/netdata-v2.13.1.tar.gz"
  sha256 "324f459aca8e9d7112c13c17aa8621d7b8f68d68016cf2840c13d3468859d869"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "46139c06edaf8f0b8e76a13e40b9306229b5dd4f66f09cffc7f4b1d12aab080a"
    sha256 arm64_golden_gate: "e714510275e304d4575d76003a76bb577149c7fd11588815858c99d750b27909"
    sha256 arm64_tahoe:       "d3ac511abc56df7ddff182465d2e226f65f688c36162dc4bda05133f797e271c"
    sha256 arm64_sequoia:     "77acc61c9fb94d288431c92925566c6597ee424d479e8ceea70765a465223cb5"
    sha256 arm64_linux:       "070b6f30496e1c5a12c393675d895eaf0abd2961b21f09bed3dd9328fca28f9b"
    sha256 x86_64_linux:      "4443dde35a361540686edf9909bbea98a171cb8fe703234435a7d7586a12a8af"
  end

  depends_on "cmake" => :build
  depends_on "corrosion" => :build
  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "abseil"
  depends_on "brotli"
  depends_on "dlib"
  depends_on "json-c"
  depends_on "libuv"
  depends_on "libyaml"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "protobuf"
  depends_on "snappy"
  depends_on "zstd"

  uses_from_macos "curl"

  on_linux do
    depends_on "bison" => :build
    depends_on "flex" => :build
    depends_on "elfutils"
    depends_on "freeipmi"
    depends_on "libcap"
    depends_on "libmnl"
    depends_on "systemd"
    depends_on "util-linux"
    depends_on "zlib-ng-compat"
  end

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"

    # Fix to error: no member named 'tcps_sc_zonefail' in 'struct tcpstat'
    # Issue ref: https://github.com/netdata/netdata/issues/20985
    if OS.mac? && MacOS.version >= :tahoe
      inreplace "src/collectors/macos.plugin/macos_sysctl.c",
                'rrddim_set(st, "SyncookiesFailed", tcpstat.tcps_sc_zonefail);',
                ""
    end

    # Install files using Homebrew's directory layout rather than relative to root.
    inreplace "CMakeLists.txt", "set(BINDIR usr/sbin)", "set(BINDIR sbin)"
    inreplace %w[InstallLayout Options SystemFiles].map { |m| "packaging/cmake/Modules/Netdata#{m}.cmake" },
              '"usr/', '"'
    inreplace "packaging/cmake/Modules/NetdataInstallLayout.cmake" do |s|
      s.gsub! '"etc/', "\"#{etc}/"
      s.gsub! '"var/', "\"#{var}/"
      s.gsub! %r{\$\{NETDATA_RUNTIME_PREFIX\}/(\$\{(?:CACHE|CONFIG|LOG|VARLIB)_DEST\})}, "\\1"
    end

    # Fix not to use `fetchContent` for `dlib` library
    # Issue ref: https://github.com/netdata/netdata/issues/20147
    inreplace "CMakeLists.txt", "netdata_bundle_dlib()", "find_package(dlib REQUIRED)"
    inreplace "packaging/cmake/Modules/NetdataDaemon.cmake", "netdata_add_dlib_to_target(netdata)", ""

    # Skip the stock IP intelligence data that `deb` packages require but is not in the tarball
    inreplace "packaging/cmake/Modules/NetdataTopologyIPIntel.cmake",
              'elseif(NETDATA_PACKAGE_KIND MATCHES "^(deb|rpm)$")', "elseif(FALSE)"

    args = %w[
      -DNETDATA_PACKAGE_KIND=deb
      -DENABLE_PLUGIN_NFACCT=OFF
      -DENABLE_PLUGIN_XENSTAT=OFF
    ]
    # Avoid to use FetchContent for `corrosion`
    args += %w[
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (var/"cache/netdata/unittest-dbengine/dbengine").mkpath
    (var/"lib/netdata/registry").mkpath
    (var/"lib/netdata/lock").mkpath
    (var/"log/netdata").mkpath
    (var/"netdata").mkpath
  end

  service do
    run [opt_sbin/"netdata", "-D"]
    working_dir var
  end

  test do
    directories = prefix.children(false).map(&:to_s)
    %w[usr var etc].each { |dir| refute_includes directories, dir }

    system sbin/"netdata", "-W", "set", "registry", "netdata unique id file",
                           "#{testpath}/netdata.unittest.unique.id",
                           "-W", "set", "registry", "netdata management api key file",
                           "#{testpath}/netdata.api.key"
  end
end
