class Lavinmq < Formula
  desc "Message broker implementing the AMQP 0-9-1 and MQTT protocols"
  homepage "https://lavinmq.com"
  url "https://github.com/cloudamqp/lavinmq/archive/refs/tags/v2.12.2.tar.gz"
  sha256 "57c158c1927cc43b530475d6d1531cc1bc293ed183db739e7d86291e8aa71a2c"
  license "Apache-2.0"
  head "https://github.com/cloudamqp/lavinmq.git", branch: "main"

  bottle do
    manifest_sha256 "93dcc6d8f69ac6fddf8d3407692fda64cf7503c1a54e8db250ebb588a08258b9"
    sha256 cellar: :any, arm64_golden_gate: "642978458648fbda57c2856b9873c406124c0029705700ce7b9be9ebe820080f"
    sha256 cellar: :any, arm64_tahoe:       "2590ecf625b53246e4fe650c53f3f73619f73c1d9c6f01eb508e6fed2ec1944e"
    sha256 cellar: :any, arm64_sequoia:     "5f2d4cbc27a5fcc5cd7bb14e7a9258f8d4b2ff7cc83551f031c23482784cc9e4"
    sha256 cellar: :any, arm64_linux:       "414be3c90fb0c3a02e95b7d0a6939376b1081c56b186e9ab577d61b8c1640beb"
    sha256 cellar: :any, x86_64_linux:      "f227874afc2ed5912f3534a384ff4bfcf8f2803d4d5498ec2b62b76e6d23c920"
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
