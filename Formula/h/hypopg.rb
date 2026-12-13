class Hypopg < Formula
  desc "Hypothetical Indexes for PostgreSQL"
  homepage "https://github.com/HypoPG/hypopg"
  url "https://github.com/HypoPG/hypopg/archive/refs/tags/1.4.6.tar.gz"
  sha256 "29501c5815c6adfd6f63a08c00ecb61ae04d9355053e72b51b1acae5a9513a3e"
  license "PostgreSQL"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a2b155ea81ab3e1b263725502357b20f4cf6f27c8052d1b19d62db99c8c1456c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff2c7efff600be6ca88ce2e1e7a8c9dee6d5eb0d6b6f94abfb91dbac7a98abe7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "338aa4e8638bc25cd8fcab1994f781e030678c295d316c4ce3278db1e897303d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ebe6b03e5355f2521d8149f85ac020eef01f6bd2815fcb0e0da5924ef070830"
    sha256 cellar: :any,                 arm64_linux:       "1e88a6ba8405bef8307c8b5969c27d12f3247c29c17acf76d85bf192ec461249"
    sha256 cellar: :any,                 x86_64_linux:      "0d309034abced2d3ec9268d8464a8f985b27b31d239a5631f4b90b4eed529ec7"
  end

  depends_on "postgresql@18" => [:build, :test]
  depends_on "postgresql@19" => [:build, :test]

  def postgresqls
    deps(/\Apostgresql@/).map(&:to_formula).sort_by(&:version)
  end

  allow_network_access! :test

  def install
    odie "Too many postgresql dependencies!" if postgresqls.count > 2

    postgresqls.each do |postgresql|
      ENV["PG_CONFIG"] = postgresql.opt_bin/"pg_config"
      system "make"
      system "make", "install", "pkglibdir=#{lib}/#{postgresql.name}",
                                "datadir=#{share}/#{postgresql.name}",
                                "pkgincludedir=#{include}/#{postgresql.name}"
      system "make", "clean"
    end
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
        port = #{port}
        unix_socket_directories = '#{testpath}'
      EOS
      system pg_ctl, "start", "-D", datadir, "-l", testpath/"log-#{postgresql.name}"
      begin
        system psql, "-h", testpath, "-p", port.to_s, "-c", "CREATE EXTENSION hypopg;", "postgres"
      ensure
        system pg_ctl, "stop", "-D", datadir
      end
    end
  end
end
