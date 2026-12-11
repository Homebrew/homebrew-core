class Pgbadger < Formula
  desc "Log analyzer for PostgreSQL"
  homepage "https://pgbadger.darold.net/"
  url "https://github.com/darold/pgbadger/archive/refs/tags/v13.4.tar.gz"
  sha256 "1f8fb78dab6ed424b4b101420c64a132c1980e86abfc9e1ce3036e4abb061d3e"
  license "PostgreSQL"
  head "https://github.com/darold/pgbadger.git", branch: "master"

  bottle do
    manifest_sha256 "5c16e0b3c4fd2c1ec99fbdb782556bd9dde5df1f8c6a1aac3da2ca66ec0f9900"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c652dc308fea5275d3bfb2e1ee84588029f04f8a58f9550bef63039d2fb8ddd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c652dc308fea5275d3bfb2e1ee84588029f04f8a58f9550bef63039d2fb8ddd1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c652dc308fea5275d3bfb2e1ee84588029f04f8a58f9550bef63039d2fb8ddd1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0bf50fd27c0773ac85494f16075644cb5178ddb9f696bcfdaa59f5729f8fe761"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0bf50fd27c0773ac85494f16075644cb5178ddb9f696bcfdaa59f5729f8fe761"
  end

  deny_network_access!

  def install
    system "perl", "Makefile.PL", "DESTDIR=#{buildpath}"
    system "make"
    system "make", "install"

    man_dir = if OS.mac?
      "share/man/man1"
    else
      "man/man1"
    end
    bin.install "usr/local/bin/pgbadger"
    man1.install "usr/local/#{man_dir}/pgbadger.1p"
  end

  def caveats
    <<~EOS
      You must configure your PostgreSQL server before using pgBadger.
      Edit postgresql.conf (in #{var}/postgres if you use Homebrew's
      PostgreSQL), set the following parameters, and restart PostgreSQL:

        log_destination = 'stderr'
        log_line_prefix = '%t [%p]: [%l-1] user=%u,db=%d '
        log_statement = 'none'
        log_duration = off
        log_min_duration_statement = 0
        log_checkpoints = on
        log_connections = on
        log_disconnections = on
        log_lock_waits = on
        log_temp_files = 0
        lc_messages = 'C'
    EOS
  end

  test do
    (testpath/"server.log").write <<~EOS
      LOG:  autovacuum launcher started
      LOG:  database system is ready to accept connections
    EOS
    system bin/"pgbadger", "-f", "syslog", "server.log"
    assert_path_exists testpath/"out.html"
  end
end
