class Pgbouncer < Formula
  desc "Lightweight connection pooler for PostgreSQL"
  homepage "https://www.pgbouncer.org/"
  url "https://www.pgbouncer.org/downloads/files/1.26.2/pgbouncer-1.26.2.tar.gz"
  sha256 "bc3c7241160cda1648d34a89bea317b2a0be5db0a276b4232b4a880d603956d7"
  license "ISC"

  livecheck do
    url "https://www.pgbouncer.org/downloads/"
    regex(/href=.*?pgbouncer[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6e094ec203054c9276f02382d1ad496efe90eddd880344106e9da208128ae02e"
    sha256 cellar: :any, arm64_golden_gate: "cf97c79c077dfe2a799cf76a0c78df062d7708cf570e1347a1ab1ada75969fda"
    sha256 cellar: :any, arm64_tahoe:       "54cfe961ae51bf483f918b3a293c9f2249149d68ca14ef78c93dd32955587a44"
    sha256 cellar: :any, arm64_sequoia:     "46c7dd6b09b15369f7c2c31af107f9c3ec51911561763b4816bd686b80890ad0"
    sha256 cellar: :any, arm64_linux:       "31b78948217ce28c818b1434e8cb357ad7b95c6021eb878a06b94f4951223122"
    sha256 cellar: :any, x86_64_linux:      "bcbe2c61247887841c0872474c5bd5a56fdc575fd4825fd96e2fa29e98caf5ce"
  end

  head do
    url "https://github.com/pgbouncer/pgbouncer.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "openssl@4"

  uses_from_macos "python" => :build

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args
    system "make", "install"
    bin.install "etc/mkauth.py"
    inreplace "etc/pgbouncer.ini" do |s|
      s.gsub!(/logfile = .*/, "logfile = #{var}/log/pgbouncer.log")
      s.gsub!(/pidfile = .*/, "pidfile = #{var}/run/pgbouncer.pid")
      s.gsub!(/auth_file = .*/, "auth_file = #{etc}/userlist.txt")
    end
    etc.install %w[etc/pgbouncer.ini etc/userlist.txt]

    (var/"log").mkpath
    (var/"run").mkpath
  end

  def caveats
    <<~EOS
      The config file: #{etc}/pgbouncer.ini is in the "ini" format and you
      will need to edit it for your particular setup. See:
      https://pgbouncer.github.io/config.html

      The auth_file option should point to the #{etc}/userlist.txt file which
      can be populated by the #{bin}/mkauth.py script.
    EOS
  end

  service do
    run [opt_bin/"pgbouncer", "-q", etc/"pgbouncer.ini"]
    keep_alive true
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pgbouncer -V")
  end
end
