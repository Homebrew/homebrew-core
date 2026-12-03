class DsdaDoom < Formula
  desc "Fork of prboom+ with a focus on speedrunning"
  homepage "https://github.com/kraflab/dsda-doom"
  url "https://github.com/kraflab/dsda-doom/archive/refs/tags/v0.30.2.tar.gz"
  sha256 "702fa19d03bc386f02b0126f7042888c320baa6a293ce2b5793877efc34c8076"
  license "GPL-2.0-only"
  head "https://github.com/kraflab/dsda-doom.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e6131941009720ff06364641083bde24211c3e380094b19070c0866fb61e61ef"
    sha256 arm64_golden_gate: "b8b562f8c053ec88e9a1c84d366239b8d879c41c32c44466a07d8155f1c4c4de"
    sha256 arm64_tahoe:       "ca6b0b76e95ce634d6f0f758650271bb5afab5e6d8a24b241474bb830aadfefd"
    sha256 arm64_sequoia:     "84a71df699809e4b7d011ae6c0434154ccca51484322a02f417add2e44cc5241"
    sha256 arm64_linux:       "bda0c1360714e0e98d89308befca53e366efd4359705e599b56a9f4747bc5e40"
    sha256 x86_64_linux:      "65f20c02493399c59af987b770ad88685f193ce7f7952eebde202dca6762e1a8"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "fluid-synth"
  depends_on "libsndfile"
  depends_on "libvorbis"
  depends_on "libxmp"
  depends_on "libzip"
  depends_on "mad"
  depends_on "portmidi"
  depends_on "sdl2-compat"
  depends_on "sdl2_image"
  depends_on "sdl2_mixer"

  on_linux do
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  def doomwaddir(root)
    root/"share/games/doom"
  end

  deny_network_access!

  def install
    system "cmake", "-S", "prboom2", "-B", "build",
                    "-DDOOMWADDIR=#{doomwaddir(HOMEBREW_PREFIX)}",
                    "-DDSDAPWADDIR=#{libexec}",
                    "-DSTRICT_FIND=ON",
                    "-DWITH_FLUIDSYNTH=ON",
                    "-DWITH_IMAGE=ON",
                    "-DWITH_MAD=ON",
                    "-DWITH_PORTMIDI=ON",
                    "-DWITH_VORBISFILE=ON",
                    "-DWITH_XMP=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (libexec/"post-install").write <<~SH
      #!/bin/sh
      set -e
      parent="#{HOMEBREW_PREFIX}/share/games"
      if [ -L "$parent" ]; then
        original="$(cd "$parent" && pwd -P)"
        rm "$parent"
        mkdir -p "$parent"
        if [ -d "$original" ]; then
          for child in "$original"/* "$original"/.[!.]* "$original"/..?*; do
            [ -e "$child" ] || [ -L "$child" ] || continue
            ln -s "$child" "$parent/$(basename "$child")"
          done
        fi
      fi
      mkdir -p "$parent/doom"
    SH
    chmod 0755, libexec/"post-install"
  end

  post_install_steps do
    run "post-install", base: :libexec
  end

  def caveats
    <<~EOS
      For DSDA-Doom to find your WAD files, place them in:
        #{doomwaddir(HOMEBREW_PREFIX)}
    EOS
  end

  test do
    expected_output = "dsda-doom v#{version.major_minor_patch}"
    assert_match expected_output, shell_output("#{bin}/dsda-doom -iwad invalid_wad 2>&1", 255)
  end
end
