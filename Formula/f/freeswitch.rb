class Freeswitch < Formula
  desc "Telephony platform to route various communication protocols"
  homepage "https://freeswitch.org"
  url "https://files.freeswitch.org/releases/freeswitch/freeswitch-1.11.5.-release.tar.gz"
  version "1.11.5"
  sha256 "dafd95e7b8cf390c82f7fcea7171e4b12da526fffe9c67489d88023f24418359"
  license all_of: [
    "MPL-1.1",
    "LGPL-2.1-only", # spandsp
  ]
  head "https://github.com/signalwire/freeswitch.git", branch: "master"

  livecheck do
    url :head
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "6ec94aeb11484623971bb8d557c65e995690a1eb1db38cd19ced228170ff23ad"
    sha256 arm64_golden_gate: "82419876e7ab509f1d9c5c0239fb05472a3eb4742158ed88d467dcc77cfc0568"
    sha256 arm64_tahoe:       "8ac4ec5861fc12431159f555e76200bf38386dff8612a5b93c5647d06a62807b"
    sha256 arm64_sequoia:     "c254f563ca4a985c51447c32d07e8974089790779bd163ed45bae50819c5b50b"
    sha256 arm64_linux:       "cf95f00dd0b61bb16400c2671ae82db77ab91b7708a7020b357c773ac625f995"
    sha256 x86_64_linux:      "ab21c8594b2c5d68ad6a7bdf84744435ae11caf03e532a786ac49d6f98c3ced7"
  end

  depends_on "autoconf" => :build # for `spandsp`
  depends_on "automake" => :build # for `spandsp`
  depends_on "libtool" => :build # for `spandsp`
  depends_on "pkgconf" => :build

  depends_on "freetype"
  depends_on "jpeg-turbo"
  depends_on "ldns"
  depends_on "libks"
  depends_on "libnatpmp"
  depends_on "libpng"
  depends_on "libpq"
  depends_on "libsndfile"
  depends_on "libtiff"
  depends_on "lua"
  depends_on "miniupnpc"
  depends_on "opencore-amr"
  depends_on "openssl@4"
  depends_on "opus"
  depends_on "pcre2"
  depends_on "signalwire-client-c"
  depends_on "sofia-sip"
  depends_on "speex"
  depends_on "speexdsp"
  depends_on "sqlite"
  depends_on "srtp"

  uses_from_macos "curl"
  uses_from_macos "libedit"

  on_linux do
    depends_on "libuuid"
  end

  on_intel do
    depends_on "nasm" => :build
  end

  #----------------------- Begin sound file resources -------------------------
  sounds_url_base = "https://files.freeswitch.org/releases/sounds"

  #---------------
  # music on hold
  #---------------
  resource "sounds-music-8000" do
    url "#{sounds_url_base}/freeswitch-sounds-music-8000-1.0.52.tar.gz"
    version "1.0.52"
    sha256 "2491dcb92a69c629b03ea070d2483908a52e2c530dd77791f49a45a4d70aaa07"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/moh_version.txt"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-music-16000" do
    url "#{sounds_url_base}/freeswitch-sounds-music-16000-1.0.52.tar.gz"
    version "1.0.52"
    sha256 "93e0bf31797f4847dc19a94605c039ad4f0763616b6d819f5bddbfb6dd09718a"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/moh_version.txt"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-music-32000" do
    url "#{sounds_url_base}/freeswitch-sounds-music-32000-1.0.52.tar.gz"
    version "1.0.52"
    sha256 "4129788a638b77c5f85ff35abfcd69793d8aeb9d7833a75c74ec77355b2657a9"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/moh_version.txt"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-music-48000" do
    url "#{sounds_url_base}/freeswitch-sounds-music-48000-1.0.52.tar.gz"
    version "1.0.52"
    sha256 "cc31cdb5b1bd653850bf6e054d963314bcf7c1706a9bf05f5a69bcbd00858d2a"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/moh_version.txt"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
    end
  end

  #-----------
  # sounds-en
  #-----------
  resource "sounds-en-us-callie-8000" do
    url "#{sounds_url_base}/freeswitch-sounds-en-us-callie-8000-1.0.53.tar.gz"
    version "1.0.53"
    sha256 "24a2baad88696169950c84cafc236124b2bfa63114c7c8ac7d330fd980c8db05"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/sounds_version.txt"
      regex(/^en-us-callie v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-en-us-callie-16000" do
    url "#{sounds_url_base}/freeswitch-sounds-en-us-callie-16000-1.0.53.tar.gz"
    version "1.0.53"
    sha256 "3540235ed8ed86a3ec97d98225940f4c6bc665f917da4b3f2e1ddf99fc41cdea"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/sounds_version.txt"
      regex(/^en-us-callie v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-en-us-callie-32000" do
    url "#{sounds_url_base}/freeswitch-sounds-en-us-callie-32000-1.0.53.tar.gz"
    version "1.0.53"
    sha256 "6f5a572f9c3ee1a035b9b72673ffd9db57a345ce0d4fb9f85167f63ac7ec386a"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/sounds_version.txt"
      regex(/^en-us-callie v?(\d+(?:\.\d+)+)$/i)
    end
  end
  resource "sounds-en-us-callie-48000" do
    url "#{sounds_url_base}/freeswitch-sounds-en-us-callie-48000-1.0.53.tar.gz"
    version "1.0.53"
    sha256 "980591a853fbf763818eb77132ea7e3ed876f8c4701e85070d612e1ebba09ae9"

    livecheck do
      url "https://raw.githubusercontent.com/signalwire/freeswitch/refs/tags/v#{LATEST_VERSION}/build/sounds_version.txt"
      regex(/^en-us-callie v?(\d+(?:\.\d+)+)$/i)
    end
  end

  #------------------------ End sound file resources --------------------------

  # Using same source tarball as upstream's `signalwire/signalwire/spandsp` formula:
  # https://github.com/signalwire/homebrew-signalwire/blob/master/Formula/spandsp.rb
  resource "spandsp" do
    url "https://github.com/freeswitch/spandsp/archive/refs/tags/v3.1.1.tar.gz"
    sha256 "71b3f1492cd5ca3dacdaa7eb6b54f5d14e0e2267ae0a1df09a87ca93cfeb1401"
  end

  deny_network_access!

  def install
    resource("spandsp").stage do
      system "autoreconf", "--force", "--install", "--verbose"
      system "./configure", "--disable-silent-rules", *std_configure_args(prefix: libexec)
      system "make", "install"
      ENV.append_path "PKG_CONFIG_PATH", libexec/"lib/pkgconfig"
    end

    system "./bootstrap.sh", "-j" if build.head?

    # Reject FFmpeg dependency due to MPL-1.1 incompatibility with GPL
    # Ref: https://www.gnu.org/licenses/license-list.html#MPL
    # Ref: https://www.mozilla.org/en-US/MPL/1.1/FAQ/
    # Ref: https://github.com/signalwire/freeswitch/blob/master/src/mod/applications/mod_av/mod_av.c#L5
    odie "MPL-1.1 is incompatible with FFmpeg's GPL license" if deps.any? { |dep| dep.name.start_with? "ffmpeg" }
    inreplace "modules.conf", %r{^applications/mod_av$}, "#\\0"

    # Workaround for opus_parse.h using true/false which are keywords in C23
    ENV.append "CFLAGS", "-std=gnu17" if DevelopmentTools.clang_build_version >= 1700

    # Bundled libyuv builds its dotprod, i8mm, SVE and SME kernels with their own `-march`
    # flags and selects them at runtime with its own CPU detection
    ENV.runtime_cpu_detection if Hardware::CPU.arm?

    args = %W[
      --enable-shared
      --enable-static
      --exec_prefix=#{prefix}
    ]
    # Fails on ARM: https://github.com/signalwire/freeswitch/issues/1450
    args << "--disable-libvpx" if Hardware::CPU.arm?

    system "./configure", *args, *std_configure_args
    system "make", "all"
    system "make", "install"

    # Should be equivalent to: system "make", "cd-moh-install"
    mkdir_p pkgshare/"sounds/music"
    [8, 16, 32, 48].each do |n|
      resource("sounds-music-#{n}000").stage do
        cp_r ".", pkgshare/"sounds/music"
      end
    end

    # Should be equivalent to: system "make", "cd-sounds-install"
    mkdir_p pkgshare/"sounds/en"
    [8, 16, 32, 48].each do |n|
      resource("sounds-en-us-callie-#{n}000").stage do
        cp_r ".", pkgshare/"sounds/en"
      end
    end
  end

  service do
    run [opt_bin/"freeswitch", "-nc", "-nonat"]
    keep_alive true
  end

  test do
    system bin/"freeswitch", "-version"
  end
end
