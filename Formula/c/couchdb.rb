class Couchdb < Formula
  desc "Apache CouchDB database server"
  homepage "https://couchdb.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=couchdb/source/3.5.4/apache-couchdb-3.5.4.tar.gz"
  mirror "https://archive.apache.org/dist/couchdb/source/3.5.4/apache-couchdb-3.5.4.tar.gz"
  sha256 "cb673af5621bb945d6dd72ab2b63513fb859b5dbf139957c77831ff79fb16ca4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ee0116d169d871471b52fef57bf6f15431e182c8c0ea4a5978910c92b966d41b"
    sha256 cellar: :any, arm64_golden_gate: "f6c6bca6851985e16b2246f48686ed3b105236fe18bb0a2ee85831496a8b958d"
    sha256 cellar: :any, arm64_tahoe:       "9670b4642d222d6cdc25452e48855f4bfa4172e755db94a1cb957040faad1f7c"
    sha256 cellar: :any, arm64_sequoia:     "3ef1ac00a3f72280998a62d8f98407ac870d04d7260d5e1f78424b8979256830"
    sha256 cellar: :any, arm64_linux:       "400a797a29a5b89718a1f181c2d98371d673599bf650e55517dc9c72dd2e3cac"
    sha256 cellar: :any, x86_64_linux:      "4d2d3e01c2b73b81a85ad3d7f07a1ae32387cec9bb97c3d13444fe7c4a5eb7b6"
  end

  depends_on "autoconf" => :build
  depends_on "autoconf-archive" => :build
  depends_on "automake" => :build
  depends_on "erlang" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "icu4c@79"
  depends_on "openssl@4"

  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "ejabberd", because: "both install `jiffy` lib"

  allow_network_access! :test

  def install
    system "./configure", "--disable-spidermonkey", "--js-engine=quickjs"
    system "make", "release"
    # setting new database dir
    inreplace "rel/couchdb/etc/default.ini", "./data", "#{var}/couchdb/data"
    # remove windows startup script
    rm("rel/couchdb/bin/couchdb.cmd")
    # install files
    prefix.install Dir["rel/couchdb/*"]
    # creating database directory
    (var/"couchdb/data").mkpath
  end

  def caveats
    <<~EOS
      CouchDB 3.x requires a set admin password set before startup.
      Add one to your #{etc}/local.ini before starting CouchDB e.g.:
        [admins]
        admin = youradminpassword
    EOS
  end

  service do
    run opt_bin/"couchdb"
    keep_alive true
  end

  test do
    cp_r prefix/"etc", testpath
    port = free_port
    inreplace "etc/local.ini", ";admin = mysecretpassword", "admin = mysecretpassword"
    inreplace "etc/default.ini" do |s|
      s.gsub! "port = 5984", "port = #{port}"
      s.gsub! "#{var}/couchdb/data", testpath/"data"
    end

    with_test_process(bin/"couchdb", "-couch_ini", testpath/"etc/default.ini", testpath/"etc/local.ini") do
      output = JSON.parse(shell_output("curl --silent --retry 5 --retry-connrefused localhost:#{port}"))
      assert_equal "Welcome", output["couchdb"]
    end
  end
end
