class SstpClient < Formula
  desc "SSTP (Microsoft's Remote Access Solution for PPP over SSL) client"
  homepage "https://gitlab.com/sstp-project/sstp-client"
  url "https://gitlab.com/sstp-project/sstp-client/-/releases/1.0.22/downloads/dist-gzip/sstp-client-1.0.22.tar.gz"
  sha256 "12c44094fd72170b1be43b5e14cc98669880f12e29a02607459c2bbcc10490de"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://gitlab.com/sstp-project/sstp-client.git", branch: "master"

  bottle do
    manifest_sha256 "f96c76b8db116b87f4833ff247175249de3fc3b0494774a1dd19bffdc60cf25a"
    sha256 arm64_golden_gate: "b09da3680d4325a818535702206ee07f2d39b552c04349e5f32c5af004e15bf9"
    sha256 arm64_tahoe:       "f519d7be95ddfb604db79f9451f40d9df26d436399b8adc1feee4f8b8c6bc3c0"
    sha256 arm64_sequoia:     "a249e484d9e9dc70bd1a714d806b0c1c623a0a42272723c712d463c0a2eaedb6"
    sha256 arm64_linux:       "a7ae354c516d23a1d78d5b4a48a99c7eba68b7c374d9214acc5826f96b1706de"
    sha256 x86_64_linux:      "c174e9aaef5d6c64fc98d25fb21712f7eb0996035d9f9b5b20c23e88d9cd00de"
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "openssl@4"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--disable-ppp-plugin",
                          "--with-runtime-dir=#{var}/run/sstpc",
                          *std_configure_args
    system "make", "install"

    # Create a directory needed by sstpc for privilege separation
    (var/"run/sstpc").mkpath
  end

  def caveats
    <<~EOS
      sstpc reads PPP configuration options from /etc/ppp/options. If this file
      does not exist yet, type the following command to create it:

      sudo touch /etc/ppp/options
    EOS
  end

  test do
    system sbin/"sstpc", "--version"
  end
end
