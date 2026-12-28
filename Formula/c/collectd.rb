class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.5.0/collectd-6.5.0.tar.bz2"
  sha256 "45749aba9a57980e4ae9ba3a8d075914e60dddd60760a4b694d775ac11e0a16a"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "58ab5672be8ea48b90b8277f01fbf75bea05d4911e7eb52bdef0ea78aa274408"
    sha256 arm64_golden_gate: "ed4b905290648f9339158d711dd84f1c073213c7e00e1387cb71a1ce23e25593"
    sha256 arm64_tahoe:       "b3f7d232f2a5d84b11c122ef8c1243af8d086f7429d94f4b13db109dae121e4c"
    sha256 arm64_sequoia:     "4314e53272162e9a0918c7ff3e317e1dedd2fe8b8e91bc5d94aca56c780f369a"
    sha256 arm64_linux:       "79fb39ce8b7cf68641c379f464157da91c97d17bb9ac4c97b9d3b2c98ccd2363"
    sha256 x86_64_linux:      "a63b4da661f3c2daa92f902a7ddd442084e859ca9c36b0593fa15e25b2f20ed4"
  end

  head do
    url "https://github.com/collectd/collectd.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libgcrypt"
  depends_on "libtool"
  depends_on "net-snmp"
  depends_on "protobuf-c"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "perl"

  on_macos do
    depends_on "libgpg-error"
  end

  deny_network_access!

  def install
    # Workaround for: Built-in generator --c_out specifies a maximum edition
    # PROTO3 which is not the protoc maximum 2023.
    # Remove when fixed in `protobuf-c`:
    # https://github.com/protobuf-c/protobuf-c/pull/711
    ENV["PROTOC_C"] = formula_opt_bin("protobuf")/"protoc"

    args = %W[
      --localstatedir=#{var}
      --disable-java
    ]
    args << "--with-perl-bindings=PREFIX=#{prefix} INSTALLSITEMAN3DIR=#{man3}" if OS.linux?

    system "./build.sh" if build.head?
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  service do
    run [opt_sbin/"collectd", "-f", "-C", etc/"collectd.conf"]
    keep_alive true
    error_log_path var/"log/collectd.log"
    log_path var/"log/collectd.log"
  end

  test do
    log = testpath/"collectd.log"
    (testpath/"collectd.conf").write <<~EOS
      LoadPlugin logfile
      <Plugin logfile>
        File "#{log}"
      </Plugin>
      LoadPlugin memory
    EOS
    with_test_process(sbin/"collectd", "-f", "-C", "collectd.conf", signal: "INT") do
      sleep 3
      assert_path_exists log, "Failed to create log file"
      assert_match "plugin \"memory\" successfully loaded.", log.read
    end
  end
end
