class Iperf3 < Formula
  desc "Update of iperf: measures TCP, UDP, and SCTP bandwidth"
  homepage "https://github.com/esnet/iperf"
  url "https://downloads.es.net/pub/iperf/iperf-3.22.2.tar.gz"
  sha256 "b9c1cc6c7e16152e0fff7921bd3a88d9d242c4670edf4df6ef815e89d9b260a4"
  license "BSD-3-Clause"

  livecheck do
    url "https://downloads.es.net/pub/iperf/"
    regex(/href=.*?iperf[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "0cf369f913d93ed53d884922fdfbdc0b9d7b498155cf22440092aebdc4204152"
    sha256 cellar: :any, arm64_golden_gate: "5276779a2b0ae19e6de7652c2be523ecd05c9ead94905203627106c9efe852e3"
    sha256 cellar: :any, arm64_tahoe:       "3fe8c31397974d025b18d62736828f382fce7d96f50bcd8e03d5dcb07b9123fa"
    sha256 cellar: :any, arm64_sequoia:     "d327764948e9f5b8313bf7e5b1b0278ae5d75c7804c6a0a68ea2deb99d23e6dc"
    sha256 cellar: :any, arm64_linux:       "9c94e54e8720c757a8244d0e6f2d61beb04e9e34a9c68af24e379157dc0861a1"
    sha256 cellar: :any, x86_64_linux:      "ae87d045a88c7418ff022a46856b4c105c304b0b59ed5c8921d96551dd27d586"
  end

  head do
    url "https://github.com/esnet/iperf.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "openssl@4"

  allow_network_access! :test

  def install
    system "./bootstrap.sh" if build.head?
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--disable-silent-rules",
                          "--disable-profiling",
                          "--with-openssl=#{openssl_prefix}",
                          *std_configure_args
    system "make", "clean" # there are pre-compiled files in the tarball
    system "make", "install"
  end

  test do
    port = free_port
    with_test_process(bin/"iperf3", "--server", "--port", port.to_s, signal: "INT") do
      sleep 1
      assert_match "Bitrate", shell_output("#{bin}/iperf3 --client 127.0.0.1 --port #{port} --time 1")
    end
  end
end
