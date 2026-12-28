class Ssdb < Formula
  desc "NoSQL database supporting many data structures: Redis alternative"
  homepage "https://ssdb.io/"
  url "https://github.com/ideawu/ssdb/archive/refs/tags/1.9.9.tar.gz"
  sha256 "a32009950114984d6e468e10d964b0ef1e846077b69d7c7615715fdfa01aaf6e"
  license "BSD-3-Clause"
  head "https://github.com/ideawu/ssdb.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "1fd6720584beca67b806ebe1f70d781f3a268e3bd8c7d9efbc3a79d5dc1248be"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f3c4abdf205208cad1e03fbe999901e1293cceaa0face88a1093717455450346"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3fe78871af08371b8d2f7fecbea63b1ff415f7071febdbd4a5ec06d7b08c2c47"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b781dfcd8a19c986f0595815cb3e9bcc8c6a98fc818e90b6d3c4b505b6379e45"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "dc7bc37501d29396dd766ca625925eef5175823250c3dac87f1b36d814ed783f"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "79bb5aad0a9002af14f96810f62717cd0249479368fecaa7e9481a7ab2b7a05e"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "fd19fa3f456c5dd8b460280a7dac3953032564b280484346376b3f3f217e1592"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "fd8b6237b70f674f8bc59c1ce2e6d57e6476915c6b01657358a451ecab5e405a"
    sha256 cellar: :any_skip_relocation, sonoma:            "6864bae902aaf95a7a55aa31e79c79a2491de19f6084e1005b02492a89b17109"
    sha256 cellar: :any_skip_relocation, ventura:           "1a620a33fde41616aa7f05016f3699b239e76a49a3740096551d64933acf9435"
    sha256 cellar: :any_skip_relocation, monterey:          "5251016f1ba03a184424fc041e61501398577ca0c1aceac23748e22bc8883f5f"
    sha256 cellar: :any_skip_relocation, big_sur:           "f92e221d20ca1a85c7ae555acd1417bba60b208a56091eb3a25d98fc788f25a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b979956e4a3d08fa70ad494d69fc7883116d7f08ddcddea15a058f7836891d1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9db77a02bd8c3ed9569919f579d4e3a3d434bfba9f4679aafbc3c2de87993478"
  end

  depends_on "autoconf" => :build

  deny_network_access!

  def install
    # Avoid building the bundled leveldb with `-msse4.2 -DLEVELDB_PLATFORM_POSIX_SSE`
    # in order to work around an Apple Silicon build error on SSE code:
    # port/port_posix_sse.cc:58:3: error: use of undeclared identifier '__get_cpuid'
    # TODO: Remove when bundled leveldb is updated or build allows linking system library
    if Hardware::CPU.arm?
      inreplace "deps/leveldb-1.20/build_detect_platform", /(PLATFORM_SSEFLAGS=)"-msse4\.2"$/, "\\1"
    end

    inreplace "tools/ssdb-cli", /^DIR=.*$/, "DIR=#{prefix}"

    system "make", "CC=#{ENV.cc}", "CXX=#{ENV.cxx}"
    system "make", "install", "PREFIX=#{prefix}"

    %w[bench cli dump repair server].each do |suffix|
      bin.install "#{prefix}/ssdb-#{suffix}"
    end

    ["run", "db/ssdb", "db/ssdb_slave", "log"].each do |dir|
      (var/dir).mkpath
    end

    inreplace "ssdb.conf" do |s|
      s.gsub! "work_dir = ./var", "work_dir = #{var}/db/ssdb/"
      s.gsub! "pidfile = ./var/ssdb.pid", "pidfile = #{var}/run/ssdb.pid"
      s.gsub! "\toutput: log.txt", "\toutput: #{var}/log/ssdb.log"
    end

    inreplace "ssdb_slave.conf" do |s|
      s.gsub! "work_dir = ./var_slave", "work_dir = #{var}/db/ssdb_slave/"
      s.gsub! "pidfile = ./var_slave/ssdb.pid", "pidfile = #{var}/run/ssdb_slave.pid"
      s.gsub! "\toutput: log_slave.txt", "\toutput: #{var}/log/ssdb_slave.log"
    end

    etc.install "ssdb.conf"
    etc.install "ssdb_slave.conf"
  end

  service do
    run [opt_bin/"ssdb-server", etc/"ssdb.conf"]
    keep_alive successful_exit: false
    error_log_path var/"log/ssdb.log"
    log_path var/"log/ssdb.log"
    working_dir var
  end

  test do
    pid = fork do
      Signal.trap("TERM") do
        system(bin/"ssdb-server", "-d", "#{HOMEBREW_PREFIX}/etc/ssdb.conf")
        exit
      end
    end
    sleep(3)
    Process.kill("TERM", pid)
  end
end
