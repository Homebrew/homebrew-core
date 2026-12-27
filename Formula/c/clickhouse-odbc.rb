class ClickhouseOdbc < Formula
  desc "Official ODBC driver implementation for accessing ClickHouse as a data source"
  homepage "https://clickhouse.com"
  # Git modules are all for bundled libraries so can use tarball without them
  url "https://github.com/ClickHouse/clickhouse-odbc/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "ab6a5a2e3b8db71510bd683cee6ab91a1f799e37b906afca09de1c7867832b53"
  license "Apache-2.0"
  head "https://github.com/ClickHouse/clickhouse-odbc.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ddeba304d61abc36b49d5d3b1f1580745f9b433f5716e74ba920777f6d430a0b"
    sha256 cellar: :any, arm64_golden_gate: "a11fc89dcf960770e2d70bc21f47606db1a2821a0ba868dd6ec7616b250a7498"
    sha256 cellar: :any, arm64_tahoe:       "2f3f74258e481f1b0d7a24076a0202459a12cf508a0935b03031007385dc88b0"
    sha256 cellar: :any, arm64_sequoia:     "36600187c3f6caca139d5357a39338d1e95897633b5eb155d324ff6fef7d303d"
    sha256 cellar: :any, arm64_linux:       "206ddbd2bbbca773b15c39cf55df85c0fcb249b387e83daf42b7761d2cebff53"
    sha256 cellar: :any, x86_64_linux:      "56122fac41cf0d18b61fb711f9f6d90b02f7c3e6c5275cd714c660f33a4b5911"
  end

  depends_on "cmake" => :build
  depends_on "poco"
  depends_on "unixodbc"
  depends_on "zstd"

  uses_from_macos "curl"

  deny_network_access!

  def install
    # Unbundle dependencies
    inreplace "CMakeLists.txt" do |s|
      s.gsub! "add_subdirectory(contrib/poco)", ""
      s.gsub! "add_subdirectory (contrib EXCLUDE_FROM_ALL)", <<~CMAKE
        find_package(ODBC REQUIRED)
        add_library(ch_contrib::unixodbc ALIAS ODBC::Driver)

        find_package(CURL REQUIRED)
        add_library(ch_contrib::curl ALIAS CURL::libcurl)

        find_package(zstd REQUIRED)
        add_library(ch_contrib::zstd ALIAS zstd::libzstd_shared)

        find_package(Poco REQUIRED Foundation)

        add_subdirectory(contrib/clickhouse-lexer)
      CMAKE
    end

    args = %w[
      -DODBC_PROVIDER=UnixODBC
    ]
    # Upstream pins 13.3, but floating-point std::to_chars needs 13.4 with older SDKs
    args << "-DCMAKE_OSX_DEPLOYMENT_TARGET=#{MacOS.version}.0" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"my.odbcinst.ini").write <<~INI
      [ODBC Drivers]
      ClickHouse ODBC Test Driver A = Installed
      ClickHouse ODBC Test Driver W = Installed

      [ClickHouse ODBC Test Driver A]
      Description = ODBC Driver for ClickHouse (ANSI)
      Driver      = #{lib}/#{shared_library("libclickhouseodbc")}
      Setup       = #{lib}/#{shared_library("libclickhouseodbc")}
      UsageCount  = 1

      [ClickHouse ODBC Test Driver W]
      Description = ODBC Driver for ClickHouse (Unicode)
      Driver      = #{lib}/#{shared_library("libclickhouseodbcw")}
      Setup       = #{lib}/#{shared_library("libclickhouseodbcw")}
      UsageCount  = 1
    INI

    (testpath/"my.odbc.ini").write <<~INI
      [ODBC Data Sources]
      ClickHouse ODBC Test DSN A = ClickHouse ODBC Test Driver A
      ClickHouse ODBC Test DSN W = ClickHouse ODBC Test Driver W

      [ClickHouse ODBC Test DSN A]
      Driver      = ClickHouse ODBC Test Driver A
      Description = DSN for ClickHouse ODBC Test Driver (ANSI)
      Url         = https://default:password@example.com:8443/query?database=default

      [ClickHouse ODBC Test DSN W]
      Driver      = ClickHouse ODBC Test Driver W
      Description = DSN for ClickHouse ODBC Test Driver (Unicode)
      Url         = https://default:password@example.com:8443/query?database=default
    INI

    ENV["ODBCSYSINI"] = testpath
    ENV["ODBCINSTINI"] = "my.odbcinst.ini"
    ENV["ODBCINI"] = "#{ENV["ODBCSYSINI"]}/my.odbc.ini"

    assert_match "Connected!",
      pipe_output("#{formula_opt_bin("unixodbc")}/isql 'ClickHouse ODBC Test DSN A'", "quit\n")

    assert_match "Connected!",
      pipe_output("#{formula_opt_bin("unixodbc")}/iusql 'ClickHouse ODBC Test DSN W'", "quit\n")
  end
end
