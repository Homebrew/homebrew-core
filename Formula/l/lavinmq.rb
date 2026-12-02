class Lavinmq < Formula
  desc "Message broker implementing the AMQP 0-9-1 and MQTT protocols"
  homepage "https://lavinmq.com"
  url "https://github.com/cloudamqp/lavinmq/archive/refs/tags/v2.12.0.tar.gz"
  sha256 "2cf7a350d7acc0403cfe6775591ede641d62b238dc558554333990f6b4ebdb45"
  license "Apache-2.0"
  head "https://github.com/cloudamqp/lavinmq.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "e6fa1e63e663e985a70d69df1de9a9713d3a4836a39b0f839cc7e94d8cf8921c"
    sha256 cellar: :any, arm64_golden_gate: "d45c59a1786cb90b4054157c2955579499305474d4e78a634055418994c1a4b8"
    sha256 cellar: :any, arm64_tahoe:       "1a9b728af6a0ca704cded846fa4be575e1992d55ce33457c771a28fa9de9a015"
    sha256 cellar: :any, arm64_sequoia:     "5ed6bb37d4cf6ca12395f90a995745be2df64029e485648f073ddf6cec7101c9"
    sha256 cellar: :any, arm64_linux:       "93b429a02dce70f1325f931b6bc5b373887f96652f382f64b959060657daa029"
    sha256 cellar: :any, x86_64_linux:      "e5b76c32d5003bdfd953652395f98a2ae5aa08cc5dc0b9fb05baff0ad8de1f48"
  end

  depends_on "crystal" => :build
  depends_on "help2man" => :build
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
