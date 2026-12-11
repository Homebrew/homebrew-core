class Citus < Formula
  desc "PostgreSQL-based distributed RDBMS"
  homepage "https://www.citusdata.com"
  url "https://github.com/citusdata/citus/archive/refs/tags/v14.4.1.tar.gz"
  sha256 "8ba4e9301cb90914ca9c9f1ef7fb6f8dfd0bb5cdd373eb9ce7f86d5d22625742"
  license "AGPL-3.0-only"
  head "https://github.com/citusdata/citus.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1c61168b9ceaf0b5c9c181f3ca70b2d938e38450b5779700ffbce346a955804e"
    sha256 cellar: :any, arm64_golden_gate: "80651774bbd3804752ad557dc3a99d04df6bc12d40a6e9d73e8d6ccd092a54d2"
    sha256 cellar: :any, arm64_tahoe:       "f02a438151e43cefb843b9ce85cc87120c65f364ba315eda6f942a56ec1c5be9"
    sha256 cellar: :any, arm64_sequoia:     "2019bac886c7353aef0b81191d57d827a0d290eb694017f6c19e846caf4316a9"
    sha256 cellar: :any, arm64_linux:       "2988e40df67a93089ee5abd5bcb2c5e575cf96a311b93ce71b7fabe18bd94509"
    sha256 cellar: :any, x86_64_linux:      "b344e01fbaeb042712fce9c1312c57f543b4080c8f3b7b83ae8e73590cecfc86"
  end

  depends_on "postgresql@17" => [:build, :test]
  depends_on "postgresql@18" => [:build, :test]
  depends_on "libpq"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "zstd"

  uses_from_macos "curl"

  def postgresqls
    deps("postgresql").map(&:to_formula).sort_by(&:version)
  end

  allow_network_access! :test

  def install
    odie "Too many postgresql dependencies!" if postgresqls.count > 2

    # We force linkage to `libpq` to allow building for multiple `postgresql@X` formulae.
    # The major soversion is hardcoded to at least make sure compatibility version hasn't changed.
    # If it does change, then need to confirm if API/ABI change impacts running on older PostgreSQL.
    libpq_args = %W[
      libpq=#{formula_opt_lib("libpq")}/#{shared_library("libpq", 5)}
      rpathdir=#{formula_opt_lib("libpq")}
    ]

    postgresqls.each do |postgresql|
      ENV["PG_CONFIG"] = postgresql.opt_bin/"pg_config"

      mkdir "build-pg#{postgresql.version.major}" do
        system "../configure", *std_configure_args
        system "make", *libpq_args
        ENV.deparallelize
        # Override the hardcoded install paths set by the PGXS makefiles.
        system "make", "install", "bindir=#{bin}",
                                  "datadir=#{share}/#{postgresql.name}",
                                  "pkglibdir=#{lib}/#{postgresql.name}",
                                  "pkgincludedir=#{include}/#{postgresql.name}"
      end
    end
  end

  test do
    ENV["LC_ALL"] = "C"

    postgresqls.each do |postgresql|
      ENV["PGDATA"] = testpath/postgresql.name
      pg_ctl = postgresql.opt_bin/"pg_ctl"
      psql = postgresql.opt_bin/"psql"
      port = free_port

      # Keep the server socket inside testpath, the only place the test sandbox allows unix sockets
      system pg_ctl, "initdb", "--options=-c port=#{port} -c shared_preload_libraries=citus " \
                               "-c unix_socket_directories=#{testpath}"
      system pg_ctl, "start", "-l", testpath/"log"
      begin
        system psql, "-h", testpath, "-p", port.to_s, "-c", "CREATE EXTENSION \"citus\";", "postgres"
      ensure
        system pg_ctl, "stop"
      end
    end
  end
end
