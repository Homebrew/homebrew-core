class Pgvector < Formula
  desc "Open-source vector similarity search for Postgres"
  homepage "https://github.com/pgvector/pgvector"
  url "https://github.com/pgvector/pgvector/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "4c51677b5620bce4544f06b34e354805ce05662be58927ae6119ce54c4d15952"
  license "PostgreSQL"

  bottle do
    manifest_sha256 "eee314adc1e6c2e58ca88c52f987dcd59837e632109ce46a1ffc9c139bcf7f1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dae239382c1d569d1768bfa3fd31cd53569fcadb4bda2542a188d98a5f0d7cc2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "08a08cd3d03882de0a6633d2363c3b050308785bfb7799206b5d10fcb9fa8360"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6208cbad2a2e70f0cb2cb89ff72499a5d93780c93a4e37cb6ee185cabc4f35b"
    sha256 cellar: :any,                 arm64_linux:       "120b9405abd4e2f71695d92672567ca0cae3c3bfef0c385a527d5700fd95a1a8"
    sha256 cellar: :any,                 x86_64_linux:      "cdf99912b2408a48eb107ba33cd1366f9925611fa2b1e47595518f1333f7e627"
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
        system psql, "-h", testpath, "-p", port.to_s, "-c", "CREATE EXTENSION vector;", "postgres"
      ensure
        system pg_ctl, "stop", "-D", datadir
      end
    end
  end
end
