class RedisAT82 < Formula
  desc "Persistent key-value database, with built-in net interface"
  homepage "https://redis.io/"
  url "https://download.redis.io/releases/redis-8.2.12.tar.gz"
  sha256 "f697480067cb8ca05fc3a54e586c6d1f9ada6efd66b33b47d3561af098ef9bb2"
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
    manifest_sha256 "669896c86a3c8bed47b5e801c9e662fd2be43c4782aff0fc038c01c9e17b2253"
    sha256 cellar: :any, arm64_golden_gate: "12092365c96c93d16c220fb26811cceaf3fe1687f8733d0a4366a85fc6164a14"
    sha256 cellar: :any, arm64_tahoe:       "1d7b4486309d6dcab66aa465c25e85a1ad02e8e77b319fa48aaa5eda9cb1551a"
    sha256 cellar: :any, arm64_sequoia:     "46c0f8480cffd5d47c0580acc23de2cde473fe0632b706b41be311b701332690"
    sha256 cellar: :any, arm64_linux:       "73b1c575fe73c6bfc23ebab93cbb4ce64dcdc197796d07d11a105fe282415655"
    sha256 cellar: :any, x86_64_linux:      "6c9af62bde1616e5ae25aca6af025af22f1504f4a626c40c799777e451082e8b"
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
