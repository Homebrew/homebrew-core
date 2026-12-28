class Citus < Formula
  desc "PostgreSQL-based distributed RDBMS"
  homepage "https://www.citusdata.com"
  url "https://github.com/citusdata/citus/archive/refs/tags/v15.0.0.tar.gz"
  sha256 "2a639a4250e37d13373e353aa94ec134e797a9604673272234da1984ec8cb8f0"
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
    manifest_sha256 "209b96c16fb9c0505781b386bb7fc858b1a7403297a8291f38d86a1617ce72c1"
    sha256 cellar: :any, arm64_golden_gate: "25d3b9f8c19a3041ef9ff27b9a91bf5e3f35f02a06d87f06d592a0cc42761ec1"
    sha256 cellar: :any, arm64_tahoe:       "87eefaa8e4ea69c63d9adbef4d57aee2007ad355317913ba51c8660dd8ff85f7"
    sha256 cellar: :any, arm64_sequoia:     "1241ef219d96bfaf972f996e70850e21591b8ee3e7b0c08883ecee7a8d27474f"
    sha256 cellar: :any, arm64_linux:       "edbc1132c541b523cb387b6f5d26ab6707cd8d1c2787812b45515dc14b43216d"
    sha256 cellar: :any, x86_64_linux:      "6b3b0f7235e945e19160548fff5ba8d6d93f659cfbbd5519d815a7728dcadca5"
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
