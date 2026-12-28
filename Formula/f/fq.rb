class Fq < Formula
  desc "Brokered message queue optimized for performance"
  homepage "https://github.com/circonus-labs/fq"
  url "https://github.com/circonus-labs/fq/archive/refs/tags/v0.13.12.tar.gz"
  sha256 "4329fa7678437c2d22f021ec8a5bed2b7a7eeb608bbfe4c8749f8520011b12d3"
  license "MIT"
  head "https://github.com/circonus-labs/fq.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "d39f021b8faf8383ae1ff6e828f4f10945c819c7d7f93a1f9ddfaaedbb45303a"
    sha256 arm64_golden_gate: "11bf8210652d607ffc390a25027710e50fcfd1bbfc7ecc1ec864d20420f5a48b"
    sha256 arm64_tahoe:       "bb501b2fcb1a23213210f5a7fca20c37653371ee003627355a138414b685c6f6"
    sha256 arm64_sequoia:     "1ddd4ac230f5fca010535bfc145ecde0fc54bddf42542399faeb03a3fcc5f4c0"
    sha256 arm64_linux:       "bf1e5e9af89bf903a30f41910d407c251c4d610c59815135be788d9c73db7472"
    sha256 x86_64_linux:      "a0dccbc87cf5294a144bb0d62cbd292a0a10ad1b8d4746031582f52e427b4898"
  end

  depends_on "concurrencykit"
  depends_on "jlog"

  uses_from_macos "sqlite"

  on_linux do
    depends_on "bind" => :test # for `dig`
    depends_on "libuuid"
    depends_on "openssl@4"
  end

  allow_network_access! :test

  def install
    ENV.append_to_cflags "-DNO_BCD=1"
    inreplace "Makefile", "-lbcd", ""
    inreplace "Makefile", "/usr/lib/dtrace", "#{lib}/dtrace"
    system "make", "PREFIX=#{prefix}"
    args = ["PREFIX=#{prefix}"]
    args << "ENABLE_DTRACE=0" unless OS.mac?
    system "make", "install", *args
    bin.install "fqc", "fq_sndr", "fq_rcvr"
  end

  test do
    ipv4 = shell_output("dig -4 TXT +short o-o.myaddr.l.google.com @ns1.google.com | tr -d '\"'").strip
    port = free_port
    with_test_process(sbin/"fqd", "-p", port.to_s, "-n", ipv4, "-D", "-c", testpath/"test.sqlite") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused 127.0.0.1:#{port}")
      assert_match "Circonus Fq Operational Dashboard", output
    end
  end
end
