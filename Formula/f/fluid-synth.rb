class FluidSynth < Formula
  desc "Real-time software synthesizer based on the SoundFont 2 specs"
  homepage "https://www.fluidsynth.org"
  url "https://github.com/FluidSynth/fluidsynth/archive/refs/tags/v2.6.4.tar.gz"
  sha256 "ee31ce876b17ab2d0e65f8f53269e99994e9b0621bf870dfdd1d2da750a10f9f"
  license "LGPL-2.1-or-later"
  compatibility_version 1
  head "https://github.com/FluidSynth/fluidsynth.git", branch: "master"

  bottle do
    manifest_sha256 "bfee61b47c5377091dfff2bf902478d80dc50a75519612a52104e71fb4484c84"
    sha256 cellar: :any, arm64_golden_gate: "a6438dc69f754fea050177d90ab2a784d14218c0eef1665073e306c3c5a645aa"
    sha256 cellar: :any, arm64_tahoe:       "1d2cbfe300d6ad423169c4da8b508ea1087e8decbcff9e2fb7557c9dcb229def"
    sha256 cellar: :any, arm64_sequoia:     "aeb9a879d99b68b7bdb8280bf46157b59cbfe75c55da2479183dd7cdfe26ad61"
    sha256 cellar: :any, arm64_linux:       "e5031dc024d740d2a59bea15ffc59566001daa0b7d794d123faf786fb0198415"
    sha256 cellar: :any, x86_64_linux:      "9080a435b9a0e76fec6ff4df24c0991441a99f31f9669686233a0c47e905e92d"
  end

  depends_on "cmake" => :build
  depends_on "gcem" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libsndfile"
  depends_on "readline"

  on_macos do
    depends_on "gettext"
    depends_on "portaudio"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "jack"
    depends_on "pipewire"
    depends_on "pulseaudio"
    depends_on "systemd"
  end

  resource "homebrew-test", :test do
    url "https://upload.wikimedia.org/wikipedia/commons/6/61/Drum_sample.mid"
    sha256 "a1259360c48adc81f2c5b822f221044595632bd1a76302db1f9d983c44f45a30"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -Denable-alsa=#{OS.linux?}
      -Denable-aufile=ON
      -Denable-coverage=OFF
      -Denable-coreaudio=#{OS.mac?}
      -Denable-coremidi=#{OS.mac?}
      -Denable-dbus=OFF
      -Denable-dsound=OFF
      -Denable-floats=OFF
      -Denable-fpe-check=OFF
      -Denable-framework=OFF
      -Denable-ipv6=ON
      -Denable-jack=#{OS.linux?}
      -Denable-ladspa=OFF
      -Denable-libsndfile=ON
      -Denable-midishare=OFF
      -Denable-network=ON
      -Denable-opensles=OFF
      -Denable-oboe=OFF
      -Denable-openmp=OFF
      -Denable-oss=OFF
      -Denable-pipewire=#{OS.linux?}
      -Denable-portaudio=#{OS.mac?}
      -Denable-profiling=OFF
      -Denable-pulseaudio=#{OS.linux?}
      -Denable-readline=ON
      -Denable-sdl3=OFF
      -Denable-systemd=#{OS.linux?}
      -Denable-trap-on-fpe=OFF
      -Denable-threads=ON
      -Denable-ubsan=OFF
      -Denable-wasapi=OFF
      -Denable-waveout=OFF
      -Denable-winmidi=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "sf2"
  end

  test do
    # Synthesize wav file from example midi
    resource("homebrew-test").stage testpath
    wavout = testpath/"Drum_sample.wav"
    system bin/"fluidsynth", "-F", wavout, pkgshare/"sf2/VintageDreamsWaves-v2.sf2", testpath/"Drum_sample.mid"
    assert_path_exists wavout

    # Check the pkg-config module
    ENV.append_path "PKG_CONFIG_PATH", formula_opt_lib("systemd")/"pkgconfig" if OS.linux?
    ENV.append_path "PKG_CONFIG_PATH", formula_opt_lib("readline")/"pkgconfig" if OS.mac?
    system "pkgconf", "--cflags", "--libs", "--static", lib/"pkgconfig/fluidsynth.pc"
  end
end
