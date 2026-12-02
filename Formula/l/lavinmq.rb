class Lavinmq < Formula
  desc "Message broker implementing the AMQP 0-9-1 and MQTT protocols"
  homepage "https://lavinmq.com"
  url "https://github.com/cloudamqp/lavinmq/archive/refs/tags/v2.12.0.tar.gz"
  sha256 "2cf7a350d7acc0403cfe6775591ede641d62b238dc558554333990f6b4ebdb45"
  license "Apache-2.0"
  head "https://github.com/cloudamqp/lavinmq.git", branch: "main"

  bottle do
    manifest_sha256 "2db0239a47dacd464f911f87bdd03c510c69db4bb85e1ed8427c3f7741ee993e"
    sha256 cellar: :any, arm64_golden_gate: "492f67537be949df651ad5090e6a6eb4ef2ac43f5c97a54211db16dd9e7cbc5a"
    sha256 cellar: :any, arm64_tahoe:       "0ea7005ebf5ae31cd5f916a508036e7aaf7ef6bca1905eeab21979c96da85f10"
    sha256 cellar: :any, arm64_sequoia:     "a169be25c6a1e0e30896d3193a769c03c433bdfeb02e38f59f278ebdb69b93ea"
    sha256 cellar: :any, arm64_linux:       "571050c5f937b725951b52db5894ce1d52ec778c7044d7941553a67704d78366"
    sha256 cellar: :any, x86_64_linux:      "69e2bb14633c499d0014b25fc34f634eeae95a03f26cfc7fda6c886ad10366da"
  end

  depends_on "crystal" => :build
  depends_on "help2man" => :build
  depends_on "bdw-gc"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "pcre2"

  on_macos do
    # GNU install (Makefile uses `install -D -t`); Linux's /usr/bin/install is already GNU.
    depends_on "coreutils" => :build
  end

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Fetch the shards, the web UI's JavaScript libraries and, from 2.12.0, the libgc source
    system "make", "deps"
  end

  def install
    ENV.prepend_path "PATH", formula_opt_libexec("coreutils")/"gnubin" if OS.mac?

    inreplace "extras/lavinmq.ini", /^data_dir.*/, "data_dir = #{var}/lavinmq"

    system "make", "install",
           "DOCS=",
           "PREFIX=#{prefix}",
           "SYSCONFDIR=#{buildpath}/stage/etc",
           "UNITDIR=#{buildpath}/stage/systemd",
           "SYSUSERSDIR=#{buildpath}/stage/sysusers",
           "SHAREDSTATEDIR=#{buildpath}/stage/var"

    pkgetc.install "extras/lavinmq.ini"
  end

  service do
    run [opt_bin/"lavinmq", "-c", etc/"lavinmq/lavinmq.ini"]
    keep_alive true
  end

  test do
    ENV["LAVINMQCTL_CONTROL_UNIX_PATH"] = control_unix_path = testpath/"lavinmqctl.sock"
    # Disable the TCP listeners, which the network sandbox doesn't allow
    tcp_ports = %w[amqp http mqtt mqtts metrics-http].map { |listener| "--#{listener}-port=-1" }
    with_test_process(bin/"lavinmq", "--data-dir", testpath/"data", "--control-unix-path", control_unix_path,
                      *tcp_ports) do
      30.times do
        break if control_unix_path.exist?

        sleep 1
      end
      output = shell_output("#{bin}/lavinmqctl status")
      assert_match "Uptime", output
    end
  end
end
