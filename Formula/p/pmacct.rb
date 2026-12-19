class Pmacct < Formula
  desc "Passive network monitoring tools: traffic accounting, NetFlow/IPFIX/sFlow, BGP"
  homepage "http://www.pmacct.net/"
  url "https://github.com/pmacct/pmacct/releases/download/v1.7.9/pmacct-1.7.9.tar.gz"
  sha256 "94185c33d659772035c63be0a82601bb9eb064fb4be1d68ba279b47204b2750a"
  license "GPL-2.0-or-later"
  head "https://github.com/pmacct/pmacct.git", branch: "master"

  # Not every tag gets a release tarball (v1.8.0 is tagged without one)
  livecheck do
    url :stable
    strategy :github_latest
  end

  # The bundled libcdada is bootstrapped with autoreconf during `make`.
  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "jansson"

  uses_from_macos "libpcap"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--enable-jansson", *std_configure_args
    system "make"
    system "make", "install"

    # Let pmacctd pick the default capture device instead of eth0
    inreplace "examples/pmacctd-imt.conf.example", /^pcap_interface: .*$/, "! \\0"
    pkgetc.install "examples/pmacctd-imt.conf.example" => "pmacctd.conf"
  end

  service do
    run [opt_sbin/"pmacctd", "-f", etc/"pmacct/pmacctd.conf"]
    keep_alive true
    require_root true
    log_path var/"log/pmacctd.log"
    error_log_path var/"log/pmacctd.log"
  end

  test do
    assert_match version.to_s, shell_output("#{sbin}/pmacctd -V")

    # One Ethernet/IPv4/UDP packet 192.0.2.1:12345 -> 198.51.100.2:53
    ip = [0x45, 0, 32, 0, 0, 64, 17, 0, 192, 0, 2, 1, 198, 51, 100, 2].pack("CCnnnCCnC4C4")
    frame = ("\x00" * 12).b + [0x0800].pack("n") + ip + [12345, 53, 12, 0].pack("n4") + "test"
    (testpath/"test.pcap").binwrite [0xa1b2c3d4, 2, 4, 0, 0, 65535, 1].pack("VvvlVVV") +
                                    [1_700_000_000, 0, frame.bytesize, frame.bytesize].pack("V4") + frame

    (testpath/"pmacctd.conf").write <<~EOS
      daemonize: false
      pmacctd_nonroot: true
      pcap_savefile: #{testpath}/test.pcap
      plugins: print
      aggregate: src_host, dst_host, proto, dst_port
      print_output: json
      print_output_file: #{testpath}/out.json
    EOS
    # Exit status after the savefile is consumed differs by platform (0 on Linux,
    # 1 on macOS when the core sees the plugin go away first), so check output
    output = pipe_output("#{sbin}/pmacctd -f #{testpath}/pmacctd.conf 2>&1")
    assert_match "Purging cache - END", output

    flow = JSON.parse((testpath/"out.json").read.lines.first)
    assert_equal "192.0.2.1", flow["ip_src"]
    assert_equal "198.51.100.2", flow["ip_dst"]
    assert_equal 53, flow["port_dst"]
    assert_equal 1, flow["packets"]
  end
end
