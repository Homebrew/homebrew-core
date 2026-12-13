class Valkey < Formula
  desc "High-performance data structure server that primarily serves key/value workloads"
  homepage "https://valkey.io"
  url "https://github.com/valkey-io/valkey/archive/refs/tags/9.2.2.tar.gz"
  sha256 "3f9c5968701a17f16497f77396e2d1ea658c65533a455a0584d7d93fb6c072c8"
  license all_of: [
    "BSD-3-Clause",
    "BSD-2-Clause", # deps/jemalloc, deps/linenoise, src/lzf*
    "BSL-1.0", # deps/fpconv
    "MIT", # deps/lua
    any_of: ["CC0-1.0", "BSD-2-Clause"], # deps/hdr_histogram
  ]
  compatibility_version 1
  head "https://github.com/valkey-io/valkey.git", branch: "unstable"

  bottle do
    manifest_sha256 "fb96d905a6bc0c954faf7f264e94915bdb6d7e01acecaefe8df7c300e9111569"
    sha256 cellar: :any, arm64_golden_gate: "ed8839029a5f219fc54bdca5a470c6f6871590a57b7ad3a2e702beb5e69ca66d"
    sha256 cellar: :any, arm64_tahoe:       "1abcad73204563948fbc6c208557c216f845882aabee029781fe86313b63e525"
    sha256 cellar: :any, arm64_sequoia:     "55069981c7c8168ac9fc0ca58939fe10a33b572d618b91cf9e2fc941f0b51115"
    sha256 cellar: :any, arm64_linux:       "2e94092a9b81a0d0be604bceb8902a6a45e9b506765fd80a0d7a304ca189d723"
    sha256 cellar: :any, x86_64_linux:      "16cba5bf95038a389c46bad33d4561b7b1583c3f4c79af32656e7c99fe75544d"
  end

  depends_on "openssl@4"

  conflicts_with "redis", because: "both install `redis-*` binaries"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "CC=#{ENV.cc}", "BUILD_TLS=yes"

    %w[run db/valkey log].each { |p| (var/p).mkpath }

    # Fix up default conf file to match our paths
    inreplace "valkey.conf" do |s|
      s.gsub! "/var/run/valkey_6379.pid", var/"run/valkey.pid"
      s.gsub! "dir ./", "dir #{var}/db/valkey/"
      s.sub!(/^bind .*$/, "bind 127.0.0.1 ::1")
    end

    etc.install "valkey.conf"
    etc.install "sentinel.conf" => "valkey-sentinel.conf"
  end

  service do
    run [opt_bin/"valkey-server", etc/"valkey.conf"]
    keep_alive true
    error_log_path var/"log/valkey.log"
    log_path var/"log/valkey.log"
    working_dir var
  end

  test do
    system bin/"valkey-server", "--test-memory", "2"
    %w[run db/valkey log].each { |p| assert_path_exists var/p, "#{var}/#{p} doesn't exist!" }
  end
end
