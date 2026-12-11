class Ejabberd < Formula
  desc "XMPP application server"
  homepage "https://www.ejabberd.im"
  url "https://github.com/processone/ejabberd/archive/refs/tags/26.09.tar.gz"
  sha256 "2853a0ccafc0343ba47a3a848267fd9971c521d594a29c4caa8114bc511f10ab"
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
    rebuild 1
    manifest_sha256 "55ff03a7474128f837ea6b1342985e4a1226b8cee5222fc560808d2fa5a3aaa1"
    sha256 cellar: :any, arm64_golden_gate: "b87da71b6087fc4d6e0f14529d5e2ace6e084bce4b2034eb53f9768055feaea0"
    sha256 cellar: :any, arm64_tahoe:       "f443eaca963223e2bb4a4e2606ef1d6dae495bd8fcbaa1422221f92a0c073af8"
    sha256 cellar: :any, arm64_sequoia:     "5e503a2872ac7ba226147af4f6cf59d9ee268715090535f61c5b2d29f8a84b8d"
    sha256 cellar: :any, arm64_linux:       "18d250117501102ce3024f68afa15db5c2f393d5a6aa430ba9878785846f4f41"
    sha256 cellar: :any, x86_64_linux:      "753d24b45df736f9e4787bae75aadd9d608f13b14142dc54ac4cd1c5d0aa82c4"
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
