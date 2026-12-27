class MariadbConnectorOdbc < Formula
  desc "Database driver using the industry standard ODBC API"
  homepage "https://mariadb.org/download/?tab=connector&prod=connector-odbc"
  url "https://archive.mariadb.org/connector-odbc-3.2.11/mariadb-connector-odbc-3.2.11-src.tar.gz"
  mirror "https://fossies.org/linux/misc/mariadb-connector-odbc-3.2.11-src.tar.gz/"
  sha256 "73a0510996fe8709b553c13baf3f70a658ffa9135ca076c275b67d0f1a19f213"
  license "LGPL-2.1-or-later"

  livecheck do
    url "https://downloads.mariadb.org/rest-api/connector-odbc/all-releases/?olderReleases=false"
    strategy :json do |json|
      json["releases"]&.map do |release|
        next if release["status"] != "stable"

        release["release_number"]
      end
    end
  end

  bottle do
    manifest_sha256 "d57f279401224682babcf8528b5b30da775a6b9739c309ab4093952965ed387e"
    sha256 cellar: :any, arm64_golden_gate: "5e5fec4e94ab1a5782edda6a7ca083b94b8764f8130c94621e80c95dbfd080d8"
    sha256 cellar: :any, arm64_tahoe:       "eb1f42e650000044b3b767ed18302b7489fb4d0b79b7500146d097f02fb95491"
    sha256 cellar: :any, arm64_sequoia:     "8d868d0fae3161f704b9c53416b942c4a86bab9724d6f091fb6f2b0c220b420c"
    sha256 cellar: :any, arm64_linux:       "b529472ea035a7faab822d7bdb2f08f9f78baba8b2bc1e5d9131b41e50cbdbd2"
    sha256 cellar: :any, x86_64_linux:      "6a1a21a7cad2c11070e335b65db1a0cacf80d108f9a1cf469526014a3a7e1c06"
  end

  depends_on "cmake" => :build
  depends_on "mariadb-connector-c"
  depends_on "unixodbc"

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("mariadb-connector-c")}/mariadb"
    args = %w[
      -DMARIADB_LINK_DYNAMIC=ON
      -DWITH_IODBC=OFF
      -DWITH_SSL=OPENSSL
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args

    # By default, the installer pkg is built - we don't want that.
    # maodbc limits the build to just the connector itself.
    # install/fast prevents an "all" build being invoked that a regular "install" would do.
    system "cmake", "--build", "build", "--target", "maodbc"
    system "cmake", "--build", "build", "--target", "install/fast"
  end

  test do
    output = shell_output("#{formula_opt_bin("unixodbc")}/dltest #{lib}/mariadb/#{shared_library("libmaodbc")}")
    assert_equal "SUCCESS: Loaded #{lib}/mariadb/#{shared_library("libmaodbc")}", output.chomp
  end
end
