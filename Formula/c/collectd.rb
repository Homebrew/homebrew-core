class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.1.11/collectd-6.1.11.tar.bz2"
  sha256 "0ce766ab1cd40aaf795174fe92b3f47330a2b97b12d05713be7607405a3c78c5"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "91d4d7f73e32e485bbefa3b677d97a98c7eb0a77b520e8ebce345cd2ea084e01"
    sha256 arm64_golden_gate: "a619bb256e3de8f100f64014f7f9a226d762032fc7af255611915145436118de"
    sha256 arm64_tahoe:       "2392f90541e27da919431194ee02772e82602fc3c55da956d967bf6d8b70b4d0"
    sha256 arm64_sequoia:     "53c6522dbaf411fd5fc95e092b02ad516b9a483dc339bc29fefbb53cb16a92e3"
    sha256 arm64_linux:       "c71c3d680f1e1e920781cee3bc43dfbbd4899467c0e2d70e6712c619511bb277"
    sha256 x86_64_linux:      "fb5c0be93f85d3fa9899b81885f233dd3fd726fd9a6e5a3d93fd47673f6e3acb"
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
