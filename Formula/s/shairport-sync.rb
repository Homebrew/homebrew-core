class ShairportSync < Formula
  desc "AirTunes emulator that adds multi-room capability"
  homepage "https://github.com/mikebrady/shairport-sync"
  url "https://github.com/mikebrady/shairport-sync/archive/refs/tags/5.8.2.tar.gz"
  sha256 "076aa6f2231a48d7b88687ae9c083028eec357bdad7031e736282b5f1d061b84"
  license "MIT"
  head "https://github.com/mikebrady/shairport-sync.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "acfabc2168d2e1e5720cb393a56256e1af2906b448e2306d81313113bfb6866d"
    sha256 arm64_golden_gate: "39db390dc05cb217bc104ba976ecd5418e9a7d61da00dcbc71646421b74dc656"
    sha256 arm64_tahoe:       "2380d7f654e502b2dc1149c46c0d2b1093019458e67ff55dd15c48a54d2a1bc7"
    sha256 arm64_sequoia:     "69300d6099e6b8245db86de053c955d4a9ec26dd4ffc1e65684e47947de8f630"
    sha256 arm64_linux:       "018aa4df867ab022d0642579216882c990255d720f6474d1ef6a4843accde8d2"
    sha256 x86_64_linux:      "2c2dbcb570f7d32ee722fa1b8b7ac21941cb806f67113b61f81c7a1c2607ae24"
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
