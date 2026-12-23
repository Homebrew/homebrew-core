class Pgrouting < Formula
  desc "Provides geospatial routing for PostGIS/PostgreSQL database"
  homepage "https://pgrouting.org/"
  url "https://github.com/pgRouting/pgrouting/releases/download/v4.1.0/pgrouting-4.1.0.tar.gz"
  sha256 "76b9afc0c0536192d6f2a7e2944c16a68686e9c4522fbe65fcb06ed1b7e487c1"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://github.com/pgRouting/pgrouting.git", branch: "develop"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c2e2c8b2d843d1d44913ca04c4e4c12504b3f03369105d2fad5a31649893c168"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4fcb66b3741bbbac1d404d90103d83d5eb139d548739596fa23ec96e20159a57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd333eed3e04986f02b7fb0a174dc8c8f6591c19ba577aa884fdd20271f654dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83735f6797a9a5c5b84613b7ae1b89411e98693fcdbcf4f1b27c4035855af407"
    sha256 cellar: :any,                 arm64_linux:       "209c88dc0d86fc24c1266de6375f15809e1c4b56c29d50e2b96bb3a34564e1c1"
    sha256 cellar: :any,                 x86_64_linux:      "b60b22b575e6078456a2b4e3c00ba83fdf5a83ec25dc7fd389ed536d91fbae3b"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "postgresql@18" => [:build, :test]
  depends_on "postgresql@19" => [:build, :test]
  depends_on "postgis"

  allow_network_access! :test

  def postgresqls
    deps(/\Apostgresql@/).map(&:to_formula).sort_by(&:version)
  end

  def install
    odie "Too many postgresql dependencies!" if postgresqls.count > 2

    ENV["DESTDIR"] = buildpath/"stage"

    postgresqls.each do |postgresql|
      builddir = "build-pg#{postgresql.version.major}"
      args = ["-DPOSTGRESQL_PG_CONFIG=#{postgresql.opt_bin}/pg_config"]
      # CMake MODULE libraries use .so on macOS but PostgreSQL 16+ looks for .dylib
      # Ref: https://github.com/postgres/postgres/commit/b55f62abb2c2e07dfae99e19a2b3d7ca9e58dc1a
      args << "-DCMAKE_SHARED_MODULE_SUFFIX_CXX=.dylib" if OS.mac? && postgresql.version >= 16

      system "cmake", "-S", ".", "-B", builddir, *args, *std_cmake_args
      system "cmake", "--build", builddir
      system "cmake", "--install", builddir
    end

    stage_path = File.join("stage", HOMEBREW_PREFIX)
    lib.install (buildpath/stage_path/"lib").children
    share.install (buildpath/stage_path/"share").children
  end

  test do
    ENV["LC_ALL"] = "C"
    postgresqls.each do |postgresql|
      pg_ctl = postgresql.opt_bin/"pg_ctl"
      psql = postgresql.opt_bin/"psql"
      port = free_port

      datadir = testpath/postgresql.name
      system pg_ctl, "initdb", "-D", datadir
      (datadir/"postgresql.conf").write <<~EOS, mode: "a+"

        shared_preload_libraries = 'libpgrouting-#{version.major_minor}'
        port = #{port}
        unix_socket_directories = '#{testpath}'
      EOS
      system pg_ctl, "start", "-D", datadir, "-l", testpath/"log-#{postgresql.name}"
      begin
        system psql, "-h", testpath, "-p", port.to_s, "-c", "CREATE EXTENSION \"pgrouting\" CASCADE;", "postgres"
      ensure
        system pg_ctl, "stop", "-D", datadir
      end
    end
  end
end
