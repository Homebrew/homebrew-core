class Pgroonga < Formula
  desc "PostgreSQL plugin to use Groonga as index"
  homepage "https://pgroonga.github.io/"
  url "https://packages.groonga.org/source/pgroonga/pgroonga-4.1.1.tar.gz"
  sha256 "2cf255a8f8186138a44ea60d45a579aec1147a33b11785c2b77a186ebe443d91"
  license "PostgreSQL"

  livecheck do
    url "https://pgroonga.github.io/install/source.html"
    regex(/pgroonga[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "33ec5f929d6962397f8c4d6c484d0f7a8416b516f1c20a4f05406b60d1e5dcf4"
    sha256 cellar: :any, arm64_golden_gate: "44ff8ec9f75573f0a8534be98307fa96ea67e56b3e9743979db1f562bc764ae4"
    sha256 cellar: :any, arm64_tahoe:       "fb7c6daa04cc4bdf2e06c4be91031b0fdfe319ab65c18149c6469a09ec78e8eb"
    sha256 cellar: :any, arm64_sequoia:     "e2ea5045755ed8cdbfb94823a56ea68f7d461e58549c21eff61708f4ee024c09"
    sha256 cellar: :any, arm64_linux:       "aa4d61da2c3173921a6d970ff7393d66fb02eff4e5771460ef716d3dc8204b11"
    sha256 cellar: :any, x86_64_linux:      "4d35cb182484c23691f0a3fcd65caf58fa72a4dd0680de7403cf7be042c0b071"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "postgresql@18" => [:build, :test]
  depends_on "postgresql@19" => [:build, :test]
  depends_on "groonga"
  depends_on "msgpack"
  depends_on "xxhash"

  deny_network_access!

  def postgresqls
    deps(/\Apostgresql@/).map(&:to_formula).sort_by(&:version)
  end

  def install
    odie "Too many postgresql dependencies!" if postgresqls.count > 2

    postgresqls.each do |postgresql|
      with_env(PATH: "#{postgresql.opt_bin}:#{ENV["PATH"]}") do
        args = %W[
          -Dinstall_to_postgresql=false
          -Dtest=false
          --prefix=#{prefix}
          --bindir=#{bin}
          --libdir=#{lib}/#{postgresql.name}
          --datadir=#{share}/#{postgresql.name}
          --buildtype=release
          --wrap-mode=nofallback
        ]

        system "meson", "setup", "build", *args
        system "meson", "compile", "-C", "build", "--verbose"
        system "meson", "install", "-C", "build"
      end
    end
  end

  test do
    ENV["LC_ALL"] = "C"
    postgresqls.each do |postgresql|
      pg_ctl = postgresql.opt_bin/"pg_ctl"
      psql = postgresql.opt_bin/"psql"

      datadir = testpath/postgresql.name
      system pg_ctl, "initdb", "-D", datadir
      (datadir/"postgresql.conf").write <<~CONF, mode: "a+"
        listen_addresses = ''
        unix_socket_directories = '#{testpath}'
      CONF
      system pg_ctl, "start", "-D", datadir, "-l", testpath/"log-#{postgresql.name}"
      begin
        system psql, "-h", testpath, "-c", "CREATE EXTENSION \"pgroonga\";", "postgres"
      ensure
        system pg_ctl, "stop", "-D", datadir
      end
    end
  end
end
