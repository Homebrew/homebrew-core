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
    manifest_sha256 "00974e1ab1d12c5f2f49f97a99ad0a8dbe54102a8dc2700e18f6f74f2762f60d"
    sha256 arm64_golden_gate: "f9757904ed8038cf27815cebcc01c4603b11b862c3ba552647ba7a9345f1fd83"
    sha256 arm64_tahoe:       "1a4eb26f4203031534c4b4d24361876ded4e4eac1ec99293507d1967a93770df"
    sha256 arm64_sequoia:     "2f64f0b65bcc49b10c491e367750a6ac8057a333e0591dcad4bd0ae1ad8bd5ff"
    sha256 arm64_linux:       "706bb81fa13a6fe97cd7e2349a694d8d0568b7818705ad1df91c13e343f6f460"
    sha256 x86_64_linux:      "746ac610af94c1663b19be76a9343bb0592b849b416e8a583bd697fb5b1e8272"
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
