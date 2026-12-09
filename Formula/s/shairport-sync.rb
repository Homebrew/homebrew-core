class ShairportSync < Formula
  desc "AirTunes emulator that adds multi-room capability"
  homepage "https://github.com/mikebrady/shairport-sync"
  url "https://github.com/mikebrady/shairport-sync/archive/refs/tags/5.8.1.tar.gz"
  sha256 "244190db9b458e019da1f2211c9cfd073ce1507b628d71207f6619915faed6ac"
  license "MIT"
  head "https://github.com/mikebrady/shairport-sync.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "58bd58111008b3d743958c7c8d06386768087b76a9e04daaea31185f0c6bb09d"
    sha256 arm64_golden_gate: "2ddcbaa081cc261e493cbebc237cfa84bf3cfe3696910f7594c0b1324d0a8bdc"
    sha256 arm64_tahoe:       "921373d62d0b1aea45ac427be4752c4bba3c8c35fe7730257ef3fbcedc79d55e"
    sha256 arm64_sequoia:     "31708cd7f5e9e5c0223c1801de7f19ab3fcb4fe36c7bdb4faac90eddc58b3864"
    sha256 arm64_linux:       "10aedb66dfc7b5218669c0bf78815cb5d07b9ef87663a00ced97e053d8122a72"
    sha256 x86_64_linux:      "43bc7959565a9938a3e1ef4622d5c25749a25a73f7a132e868be1f6e9573d55f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "libao"
  depends_on "libconfig"
  depends_on "libdaemon"
  depends_on "libsoxr"
  depends_on "openssl@4"
  depends_on "popt"
  depends_on "pulseaudio"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    args = %W[
      --with-libdaemon
      --with-ssl=openssl
      --with-ao
      --with-stdout
      --with-pulseaudio
      --with-pipe
      --with-soxr
      --with-metadata
      --with-piddir=#{var}/run
      --sysconfdir=#{pkgetc}
    ]
    if OS.mac?
      args << "--with-dns_sd" # Enable bonjour
      args << "--with-os=darwin"
    end
    system "./configure", *args, *std_configure_args
    system "make", "install"

    (var/"run").mkpath
  end

  service do
    run [opt_bin/"shairport-sync", "--use-stderr", "--verbose"]
    keep_alive true
    log_path var/"log/shairport-sync.log"
    error_log_path var/"log/shairport-sync.log"
  end

  test do
    output = shell_output("#{bin}/shairport-sync -V")
    if OS.mac?
      assert_match "libdaemon-OpenSSL-dns_sd-ao-PulseAudio-stdout-pipe-soxr-metadata", output
    else
      assert_match "OpenSSL-ao-PulseAudio-stdout-pipe-soxr-metadata-sysconfdir", output
    end
  end
end
