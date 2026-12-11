class Lavinmq < Formula
  desc "Message broker implementing the AMQP 0-9-1 and MQTT protocols"
  homepage "https://lavinmq.com"
  url "https://github.com/cloudamqp/lavinmq/archive/refs/tags/v2.12.1.tar.gz"
  sha256 "56f20726d5d117f18ee8fbb317616ec96f59afe82e22bf35b2ce6db8da6976ef"
  license "Apache-2.0"
  head "https://github.com/cloudamqp/lavinmq.git", branch: "main"

  bottle do
    manifest_sha256 "1438de647ce06258ff8ea58368492d1152e8cc9e522324345fce373cb3e307a4"
    sha256 cellar: :any, arm64_golden_gate: "c0a2ab8d64d102d273f17c56f71577266e1bae5145ae745cc1e7762db70da776"
    sha256 cellar: :any, arm64_tahoe:       "5eb2c8cba887a1114c59244c91a867db7ce661db38262a9b178efcc9763b7da1"
    sha256 cellar: :any, arm64_sequoia:     "fc3411cff6330ea59948fee483507305a039f0b54e11a05a09365adc82c153a8"
    sha256 cellar: :any, arm64_linux:       "602691696d6d06145dba1afdea700d07c6e4a674f2df9bbc9929e26e651f2113"
    sha256 cellar: :any, x86_64_linux:      "5bb294854eae495be727fbc182acee2a5d74c10141d9d66a235ccf6831aef7ef"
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
