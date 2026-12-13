class TransmissionCli < Formula
  desc "Lightweight BitTorrent client"
  homepage "https://transmissionbt.com/"
  url "https://github.com/transmission/transmission/releases/download/4.1.5/transmission-4.1.5.tar.xz"
  sha256 "187b86e72850fad36d0cc29ec8a7e7983668c497c674c09247be881efe386105"
  license any_of: ["GPL-2.0-only", "GPL-3.0-only"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "21f51bc525d7203271d59154766f787e0f4227c6fd2082f7e49ed4b8d19ebe50"
    sha256 arm64_golden_gate: "e07da3fffb09451fd335874058e7b042e7a78af44b1a6abe2c32519c4506f852"
    sha256 arm64_tahoe:       "d785d5881c8da556c3c8c8b223c41674d79ce169e6030b0c1402447dfa00a0fc"
    sha256 arm64_sequoia:     "997bb2a09ba63d543124bf0f7b8bafac98bc93960e3d3d1f588679491b03af33"
    sha256 arm64_linux:       "7836f5240a77f7a38678566880c61bbd9a33b851a37b0ef75bac03cda28afa7a"
    sha256 x86_64_linux:      "cc2b9b2c3bb906880dca8ac4b8046bc775b680e07f3fcbbe6475290a087983a0"
  end

  depends_on "cmake" => :build
  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "libpsl"
  depends_on "miniupnpc"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "openssl@4" # Uses CommonCrypto on macOS
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %w[
      -DENABLE_CLI=ON
      -DENABLE_DAEMON=ON
      -DENABLE_GTK=OFF
      -DENABLE_MAC=OFF
      -DENABLE_NLS=OFF
      -DENABLE_QT=OFF
      -DENABLE_TESTS=OFF
      -DENABLE_UTILS=ON
      -DENABLE_WEB=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (var/"transmission").mkpath
  end

  def caveats
    <<~EOS
      This formula only installs the command line utilities.

      Transmission.app can be downloaded directly from the website:
        https://www.transmissionbt.com/

      Alternatively, install with Homebrew Cask:
        brew install --cask transmission
    EOS
  end

  service do
    run [opt_bin/"transmission-daemon", "--foreground", "--config-dir", var/"transmission/", "--log-info",
         "--logfile", var/"transmission/transmission-daemon.log"]
    keep_alive true
  end

  test do
    system bin/"transmission-create", "-o", testpath/"test.mp3.torrent", test_fixtures("test.mp3")
    assert_match(/^magnet:/, shell_output("#{bin}/transmission-show -m #{testpath}/test.mp3.torrent"))
  end
end
