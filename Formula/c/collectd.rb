class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.1.3/collectd-6.1.3.tar.bz2"
  sha256 "83ca9cde235002acccee04a41365567837fb8567ea993993b00de5978cb737c5"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "3a4a63cb2aea5dd4611bb6edbdb11f55923286d2deb69222f03a14a6ae564adc"
    sha256 arm64_golden_gate: "be1154c7b754257af015f494090a66b056a9b72ef523cb69fb680aa9ccc99fa5"
    sha256 arm64_tahoe:       "37d7e80749f63d387865a6d879c76eb05eb6a2a09a097361b0afc1566119c1bb"
    sha256 arm64_sequoia:     "038d5d5303dae8d566280a8121b3aa2200ce3bdf9eb1c7cae34256eb969ba6e7"
    sha256 arm64_linux:       "7b5a350fb3e87cbd051bc5398858e44da690c5682b8d1f694333251f5a38e23c"
    sha256 x86_64_linux:      "59aedf2fb2968bd8b74593c5748377d0b5e57e0ecd3b8be313b087eb41a6d3e2"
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
