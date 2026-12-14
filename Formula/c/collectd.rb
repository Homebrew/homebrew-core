class Collectd < Formula
  desc "Statistics collection and monitoring daemon"
  homepage "https://collectd.org/"
  url "https://github.com/collectd/collectd/releases/download/collectd-6.2.0/collectd-6.2.0.tar.bz2"
  sha256 "83d91c935abe816d7f0d4947c2c8afa62e54d141ca0cba5eb5d8d3db8a38c5ac"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://www.collectd.org/download.html"
    regex(/href=.*?collectd[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "4ff9d66aa67830f33ad27ad25405c6dddf4bd53353dbbe27614f26199f1c4668"
    sha256 arm64_golden_gate: "5871209169d96237c5ee651a459e6393eee5d27e5473a7d24a33b520e55607bf"
    sha256 arm64_tahoe:       "3ec4c168807853bd74379f7ceac1a5382aae9d80520f7f2ecf756ac335d2ab04"
    sha256 arm64_sequoia:     "fa909e97f497a65c2497c7fddc3523659f3540979c9d10f0fd58772bd0d5ba8f"
    sha256 arm64_linux:       "3106c3ffd1b4462b362bdf7413dd0cbc3354ab979fcb43caa6af8af56bfed3a9"
    sha256 x86_64_linux:      "ab0042c14c57306837dc2b9e41e4e443b83ba0c62ffebc678ab50c745b2d01a6"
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
