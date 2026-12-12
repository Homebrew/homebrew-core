class SstpClient < Formula
  desc "SSTP (Microsoft's Remote Access Solution for PPP over SSL) client"
  homepage "https://gitlab.com/sstp-project/sstp-client"
  url "https://gitlab.com/sstp-project/sstp-client/-/releases/1.0.21/downloads/dist-gzip/sstp-client-1.0.21.tar.gz"
  sha256 "2011b1f1b5c65476280caff6876175678c17a7ae79fa3b92e4197570ab0b35b1"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://gitlab.com/sstp-project/sstp-client.git", branch: "master"

  bottle do
    manifest_sha256 "93137fee0a098ec3a45064d4ebe8d72694fee9d8227666695e711281fbd4693e"
    sha256 arm64_golden_gate: "d0ca7c034be6cd380f69474c56b7e5a2530d61c298de5b99eecceab17b4ffe1c"
    sha256 arm64_tahoe:       "7324921d3d16ae500c016fdff80b1a5326b7a51e34586ec218d838f9599442ea"
    sha256 arm64_sequoia:     "fc105a785239b796f7ca8f8f325ddd7a480ec38a2c6de46d058cacfd1d21e43d"
    sha256 arm64_linux:       "4c529b5e755f868fd8c2a68c3620f2f180cb20400c1ba5c056f0e4cc380e511b"
    sha256 x86_64_linux:      "e749f5682ef2e51153010b1908d927738eb5d0a7ee6b4163be0c3bb8f0660ebf"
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
