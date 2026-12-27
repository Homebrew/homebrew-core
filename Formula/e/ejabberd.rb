class Ejabberd < Formula
  desc "XMPP application server"
  homepage "https://www.ejabberd.im"
  url "https://github.com/processone/ejabberd/archive/refs/tags/26.12.tar.gz"
  sha256 "9944fa2dcecbd6802ccd775d624292bfb0941be397984e7c41c21fdb5ff1eb62"
  license "GPL-2.0-or-later"
  head "https://github.com/processone/ejabberd.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "907f37fdf834f907037a26d1e457c9dbfd50960f58891ae9d863ad6562d8720e"
    sha256 cellar: :any, arm64_golden_gate: "a861d935fe1b66dac6834da2ae1e52dc3c2fcdb8b26141ee8efbb4a98e225b85"
    sha256 cellar: :any, arm64_tahoe:       "11a5d49a43e6bc07db0e53fdb83e1130a353d948f876e7071e73e0153f216af9"
    sha256 cellar: :any, arm64_sequoia:     "f5eb02499a04e03d19e68b99db4b228675592c0956066b5e90a1cd94ba16f319"
    sha256 cellar: :any, arm64_linux:       "99e825324fe6ea19a6f3a185752bc17b28be4fbd386fe066d86bf964546aa0c8"
    sha256 cellar: :any, x86_64_linux:      "8b6b52a46e9c72bd8f532e8449a8bf1ef9601d17b540201d1b835aadaf2ee444"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "rebar3" => :build
  depends_on "elixir"
  depends_on "erlang"
  depends_on "gd"
  depends_on "libyaml"
  depends_on "openssl@4"

  uses_from_macos "expat"

  on_sonoma :or_older do
    depends_on "coreutils" => :build # for sha256sum
  end

  on_linux do
    depends_on "linux-pam"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "couchdb", because: "both install `jiffy` lib"

  allow_network_access! :test

  def fetch
    openssl = dep("openssl")
    ENV.append_to_cflags "-I#{openssl.opt_include}"
    ENV.append "LDFLAGS", "-L#{openssl.opt_lib}"
    ENV["MIX_REBAR3"] = formula_opt_bin("rebar3")/"rebar3"

    args = %W[
      --sysconfdir=#{etc}
      --localstatedir=#{var}
      --enable-pgsql
      --enable-mysql
      --enable-odbc
      --enable-pam
      --enable-system-deps
    ]

    # Configure the build in fetch so the conditional dependencies are resolved.
    # Also use libexec to avoid potentially conflicting copies of Erlang packages
    system "./autogen.sh"
    system "./configure", *args, *std_configure_args(libdir: libexec)

    # 26.03 Makefile runs `invites-deps` targets in parallel, which can race
    # on bootstrap zip extraction in non-interactive environments.
    ENV.deparallelize

    system "make", "deps"
    cd "deps/epam" do
      system "rebar3", "get-deps"
    end
    cd "deps/xmpp" do
      system "rebar3", "get-deps"
    end
  end

  def install
    ENV["MIX_OS_CONCURRENCY_LOCK"] = "0"
    ENV["MIX_REBAR3"] = formula_opt_bin("rebar3")/"rebar3"
    # Makefile isn't written for parallel jobs and reduce risk after disabling Mix concurrency lock
    ENV.deparallelize

    # Makefile asks `elixir` for this and gets a versioned Cellar path, which breaks on every Elixir bump
    elixir_libdir = "ELIXIR_LIBDIR_RAW=#{formula_opt_prefix("elixir")}/lib/elixir/lib"

    system "make", elixir_libdir
    system "make", "install", elixir_libdir

    (etc/"ejabberd").mkpath
    (var/"lib/ejabberd").mkpath
    (var/"spool/ejabberd").mkpath
  end

  def caveats
    <<~EOS
      If you face nodedown problems, concat your machine name to:
        /private/etc/hosts
      after 'localhost'.
    EOS
  end

  service do
    run [opt_sbin/"ejabberdctl", "foreground"]
    environment_variables HOME: var/"lib/ejabberd"
    working_dir var/"lib/ejabberd"
  end

  test do
    node = "ejabberd_test_#{Process.pid}@localhost"

    ENV["EJABBERD_BYPASS_WARNINGS"] = "true"
    ENV["EJABBERD_CONFIG_PATH"] = testpath/"ejabberd.yml"
    ENV["SPOOL_DIR"] = testpath/"spool"
    ENV["LOGS_DIR"] = testpath/"log"

    (testpath/"spool").mkpath
    (testpath/"log").mkpath

    cp etc/"ejabberd/ejabberd.yml", testpath/"ejabberd.yml"
    inreplace testpath/"ejabberd.yml", "port: 1883", "port: #{free_port}"

    output_log = testpath/"output.log"
    # `ejabberdctl` execs `beam.smp`, which outlives a TERM sent to the script alone; signal the group
    with_test_process(sbin/"ejabberdctl", "--node", node, "foreground",
                      signal: "-TERM", pgroup: true, [:out, :err] => output_log.to_s) do
      sleep 5
      assert_equal "pong\n", shell_output("#{sbin}/ejabberdctl --node #{node} ping")
      refute_match(/ERROR/i, output_log.read)
    end
  end
end
