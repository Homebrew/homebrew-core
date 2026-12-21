class ShairportSync < Formula
  desc "AirTunes emulator that adds multi-room capability"
  homepage "https://github.com/mikebrady/shairport-sync"
  url "https://github.com/mikebrady/shairport-sync/archive/refs/tags/5.9.tar.gz"
  sha256 "4f64fa88742f980be8fb376938f8a5d5eab535bfb042da3184074d5ec7d0909e"
  license "MIT"
  head "https://github.com/mikebrady/shairport-sync.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ebdbbd39a3cc9c5a40d2393feceb0c1b78e6750ebfc77d1a3a885c23177c6bfa"
    sha256 arm64_golden_gate: "3415b7b8215a0ab59e831888b35e35687d20d07c6bcb8706894667eb11650c2b"
    sha256 arm64_tahoe:       "bf272b8e63983a3e98f7bb9689257461e9f2814851f12fd3a5d50a9660011b84"
    sha256 arm64_sequoia:     "bebcac2b15cd43e6c03f34802a152b04a8712130c986c4a17fc375d78ce83a13"
    sha256 arm64_linux:       "1b343633d6351573759aec44cd30ceb064a97ad508ce8045f005abcaaea9032e"
    sha256 x86_64_linux:      "ae880020c645530b18a2c0b49786291b6910969915f9d1df77b27a1abe886a61"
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
