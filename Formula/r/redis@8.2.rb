class RedisAT82 < Formula
  desc "Persistent key-value database, with built-in net interface"
  homepage "https://redis.io/"
  url "https://download.redis.io/releases/redis-8.2.13.tar.gz"
  sha256 "34b9e449ed87a2ff452ad703a52823248a2b5d14c4652d401d99a71e5f42dacf"
  license all_of: [
    "AGPL-3.0-only",
    "BSD-2-Clause", # deps/jemalloc, deps/linenoise, src/lzf*
    "BSL-1.0", # deps/fpconv
    "MIT", # deps/lua
    any_of: ["CC0-1.0", "BSD-2-Clause"], # deps/hdr_histogram
  ]

  livecheck do
    url "https://download.redis.io/releases/"
    regex(/href=.*?redis[._-]v?(8\.2(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "7f7348e2d4bbee4f51932bc89b40be145992d209167894e086ec107b2f21ff21"
    sha256 cellar: :any, arm64_golden_gate: "e3ccb89606297760cf27c19738e5513221402ab684bf3db752f83d18b1bf90e0"
    sha256 cellar: :any, arm64_tahoe:       "3dfedbbf510b88755eb9e4942f09f07d8b0aeb3482db9479e8998deebc7b621b"
    sha256 cellar: :any, arm64_sequoia:     "a31fe51a6b408f74c24a5f74bcc2cf2c775fc043325e15d4c29be8389aefc4dc"
    sha256 cellar: :any, arm64_linux:       "35d8e419fd86ccfe87cae5086d524cf24319958388898f1909078822d0019e81"
    sha256 cellar: :any, x86_64_linux:      "f2e85dbf74edfe00bf4ebe8676bf1e9c50e5e74d87bcd83b6156c95bca71c9af"
  end

  keg_only :versioned_formula

  depends_on "openssl@4"

  allow_network_access! :test

  def install
    system "make", "install", "PREFIX=#{prefix}", "CC=#{ENV.cc}", "BUILD_TLS=yes"

    %w[run db/redis log].each { |p| (var/p).mkpath }

    # Fix up default conf file to match our paths
    inreplace "redis.conf" do |s|
      s.gsub! "/var/run/redis_6379.pid", var/"run/redis.pid"
      s.gsub! "dir ./", "dir #{var}/db/redis/"
      s.sub!(/^bind .*$/, "bind 127.0.0.1 ::1")
    end

    etc.install "redis.conf"
    etc.install "sentinel.conf" => "redis-sentinel.conf"
  end

  service do
    run [opt_bin/"redis-server", etc/"redis.conf"]
    keep_alive true
    error_log_path var/"log/redis.log"
    log_path var/"log/redis.log"
    working_dir var
  end

  test do
    system bin/"redis-server", "--test-memory", "2"
    %w[run db/redis log].each { |p| assert_path_exists var/p, "#{var}/#{p} doesn't exist!" }
  end
end
