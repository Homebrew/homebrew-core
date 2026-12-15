class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.3.0/collectd-6.3.0.tar.bz2"
  sha256 "6a6d8c92e9b4d1f0b68ebaf4924c06fe4fdb487b1f7ecce2ec10d3a13ced4f2a"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f0c4113f944133b3680056f9c75bca44dbc7fcbd926beccf6789da6bbbc472a5"
    sha256 arm64_golden_gate: "73d9eb1c60ad3da831a3f63723c4ecf806050413d2619707bdd5893e4097e5c0"
    sha256 arm64_tahoe:       "721f5f5ac528307cfd2c23749e8ec9cfdf577fcd42f2e1e352579d9c026ae466"
    sha256 arm64_sequoia:     "ced4db2048991333164370e662fe95bc56c23c9037b60d8a67af1191b4b4316f"
    sha256 arm64_linux:       "6f253dc96d9b427c23a5b01454b6ceafa0d0593f68ca11cb1d2829b474a15cae"
    sha256 x86_64_linux:      "f3d0996da02403be0d49fb08394ddb1a3262fac78a3d86c804ddd06416410d8d"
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
