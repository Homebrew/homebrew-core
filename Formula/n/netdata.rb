class Netdata < Formula
  desc "Diagnose infrastructure problems with metrics, visualizations & alarms"
  homepage "https://www.netdata.cloud/"
  url "https://github.com/netdata/netdata/releases/download/v2.13.2/netdata-v2.13.2.tar.gz"
  sha256 "4316c6d093f29b867e91756bb1296c8ca5a64d9f95f122f5a2d813125453514e"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f952800862f5541c8541017ad73f339ed7bc7def16bc41f80444c7f7b65d51db"
    sha256 arm64_golden_gate: "4874730c24c041ffdf4af5a2d0eaf9bc5200cb6d861effcaed4af2cca6d9e192"
    sha256 arm64_tahoe:       "8ae1bfe0b0da8c6f305f3031d6e814a4d0bf39f3e54db4a2f5710bc9af95c524"
    sha256 arm64_sequoia:     "eefe6b5c6397eace0e76f5a317bddd19c355ab125119506c0db1b16421c4c249"
    sha256 arm64_linux:       "7dc03fb2b64afa29f22356d6f68d2def8de7ba2fee2714bfac5a95a83d818c94"
    sha256 x86_64_linux:      "557627da592db8759b6e87e7fa209dbce82b5dd0bfa714811d831a7b11f5e60a"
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
  depends_on "sqlite" # macOS sqlite fails on sqlite3_hard_heap_limit64
  depends_on "zstd"

  uses_from_macos "curl"

  on_linux do
    depends_on "bison" => :build
    depends_on "flex" => :build
    depends_on "elfutils"
    depends_on "freeipmi"
    depends_on "libcap"
    depends_on "libmnl"
    depends_on "libuuid"
    depends_on "systemd"
    depends_on "zlib-ng-compat"
  end

  # Backport support for system sqlite
  patch do
    url "https://github.com/netdata/netdata/commit/f6debbc6bfa6bd7b45659ca824e729e399be7777.patch?full_index=1"
    sha256 "003f42d9bb647b3261a87e60749147b2e98b5a9a165afdff6644a1e85eff01fb"
    type :backport
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked", "--manifest-path", "src/crates/Cargo.toml"
    system "go", "mod", "download", "-C", "src/go"
    system "go", "mod", "download", "-C", "src/web/mcp/bridges/stdio-golang"
  end

  def install
    ENV["CARGO_NET_OFFLINE"] = "true"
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

    # Dashboard is non-free NCUL1 license, https://github.com/netdata/netdata/issues/16035
    args = %w[
      -DNETDATA_PACKAGE_KIND=deb
      -DENABLE_BUNDLED_SQLITE=OFF
      -DENABLE_DASHBOARD=OFF
      -DENABLE_LIBBACKTRACE=OFF
      -DENABLE_PLUGIN_EBPF=OFF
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

  def caveats
    "The dashboard is not included as it does not meet https://docs.brew.sh/Licence-Guidelines"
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
