class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.4.0/collectd-6.4.0.tar.bz2"
  sha256 "7e8ee2c0d51259f136b8dac6d7f7cebc46f2a37a45514f39eca8e6ce22239788"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "8f9e1388ba384aeec9f619150c93de794ebfef471c45d509168e6acfb7760f0f"
    sha256 arm64_golden_gate: "51feae97878c2eeff32fa67dfe02a61c2fab732377527d14cd381833905b940c"
    sha256 arm64_tahoe:       "24c9547db6d3c38056e29f39780da2fd053cc85b358dd28852179fae5e4d923b"
    sha256 arm64_sequoia:     "d0f9e4d8827c7b5c9f65b5b0be13082c3d32d200b4ac979a7c71287ab08c1c58"
    sha256 arm64_linux:       "884f141a37cef0c73d5edacf083101003684165895ef0243afb22b1d3b864dfb"
    sha256 x86_64_linux:      "d71028478bc9081d248a8b3a57a857c678838652d28a72cc700b04b4ff4c4b3f"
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
