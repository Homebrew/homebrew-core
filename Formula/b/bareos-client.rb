class BareosClient < Formula
  desc "Client for Bareos (Backup Archiving REcovery Open Sourced)"
  homepage "https://www.bareos.com/"
  url "https://github.com/bareos/bareos/archive/refs/tags/Release/26.0.0.tar.gz"
  sha256 "7783ce93a114685028cb1a9aa1a1d0cdd8d7d65add4516d5d3df35a2902736b7"
  license "AGPL-3.0-only"

  livecheck do
    url :stable
    regex(%r{^Release/(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "1b91fb543a2133a8f6d8f93b586b75d7a9ea2c95c86cad42b7f5657dadde1e1c"
    sha256 arm64_golden_gate: "106bd0aba1e18bb692e45a98b6af749036d733cd4a867a8a68c129287a3ad31e"
    sha256 arm64_tahoe:       "bdfa963d82d0b728aba547ec355458e547b2b39c2af2f67fa34907ed59dc9c12"
    sha256 arm64_sequoia:     "68f5a2b4eb46c8b6b4404897274c365164e3466023a8e2b66d045391eedb0405"
    sha256 arm64_linux:       "0f0b9330a23d7962a12f686e959497019bcc29beea52145d57409c385c2d4d3f"
    sha256 x86_64_linux:      "9c1ab6446fa868701888c28dd75c75f63da11292fbf4df486fddf85219fe1cfc"
  end

  depends_on "cli11" => :build
  depends_on "cmake" => :build
  depends_on "cpp-gsl" => :build
  depends_on "tl-expected" => :build
  depends_on "utf8cpp" => :build
  depends_on "fmt"
  depends_on "jansson"
  depends_on "lzo"
  depends_on "openssl@4"
  depends_on "readline"
  depends_on "xxhash"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "acl"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "bacula-fd", because: "both install a `bconsole` executable"

  deny_network_access!

  def install
    # Work around Linux build failure by disabling warnings:
    # lmdb/mdb.c:2282:13: error: variable 'rc' set but not used [-Werror=unused-but-set-variable]
    # fastlzlib.c:512:63: error: unused parameter ‘output_length’ [-Werror=unused-parameter]
    # Upstream issue: https://bugs.bareos.org/view.php?id=1504
    if OS.linux?
      ENV.append_to_cflags "-Wno-unused-but-set-variable"
      ENV.append_to_cflags "-Wno-unused-parameter"
    end

    # Work around hardcoded paths forced static linkage on macOS
    inreplace "core/cmake/BareosFindAllLibraries.cmake", "set(OPENSSL_USE_STATIC_LIBS 1)", ""
    inreplace "core/CMakeLists.txt", "/opt/openssl@3)", "/opt/openssl@4)"

    inreplace "core/src/filed/CMakeLists.txt",
              "bareos-fd PROPERTIES INSTALL_RPATH \"@loader_path/../${libdir}\"",
              "bareos-fd PROPERTIES INSTALL_RPATH \"${libdir}\""

    # `cpp-gsl` is 5.x and GSL's config is SameMajorVersion, so CPM's 4.0.0 request would fetch instead
    inreplace "cmake/BareosCpmPackages.cmake",
              "  NAME Microsoft.GSL\n  VERSION \"4.0.0\"",
              "  NAME Microsoft.GSL\n  VERSION \"5.0.0\""

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args,
                    "-DCPM_LOCAL_PACKAGES_ONLY=ON",
                    "-DENABLE_PYTHON=OFF",
                    "-Dworkingdir=#{var}/lib/bareos",
                    "-Darchivedir=#{var}/bareos",
                    "-Dconfdir=#{etc}/bareos",
                    "-Dconfigtemplatedir=#{lib}/bareos/defaultconfigs",
                    "-Dscriptdir=#{lib}/bareos/scripts",
                    "-Dplugindir=#{lib}/bareos/plugins",
                    "-Dfd-password=XXX_REPLACE_WITH_CLIENT_PASSWORD_XXX",
                    "-Dmon-fd-password=XXX_REPLACE_WITH_CLIENT_MONITOR_PASSWORD_XXX",
                    "-Dbasename=XXX_REPLACE_WITH_LOCAL_HOSTNAME_XXX",
                    "-Dhostname=XXX_REPLACE_WITH_LOCAL_HOSTNAME_XXX",
                    "-Dclient-only=ON",
                    "-DENABLE_LZO=ON"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  post_install_steps do
    mkdir_p "lib/bareos", base: :var
    unless_path_exists "{{etc}}/bareos/bareos-fd.d" do
      run "bareos/scripts/bareos-config", args: ["deploy_config", "bareos-fd"], base: :lib
      run "bareos/scripts/bareos-config", args: ["deploy_config", "bconsole"], base: :lib
    end
  end

  service do
    run [opt_sbin/"bareos-fd", "-f"]
    require_root true
    log_path var/"run/bareos-fd.log"
    error_log_path var/"run/bareos-fd.log"
  end

  test do
    # Check if bareos-fd starts at all.
    assert_match version.to_s, shell_output("#{sbin}/bareos-fd -? 2>&1")
    # Check if the configuration is valid.
    system sbin/"bareos-fd", "-t"
  end
end
