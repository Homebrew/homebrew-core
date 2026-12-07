class Brogue < Formula
  desc "Roguelike game"
  homepage "https://sites.google.com/site/broguegame/"
  url "https://github.com/tmewett/BrogueCE/archive/refs/tags/v1.16.tar.gz"
  sha256 "344ba39fb36277008672a4f4278fdfbee2aa5c40b354f2f609c1ae30c25e3608"
  license "AGPL-3.0-or-later"
  head "https://github.com/tmewett/BrogueCE.git", branch: "master"

  bottle do
    manifest_sha256 "8e0ed7725c9d95479e740752d31d508a8289bfa132c654506277a7217d2b22f5"
    sha256 arm64_golden_gate: "3a839a84b63fabafffe6f3612dd84792837cfcae50a4447caa744722759e48e6"
    sha256 arm64_tahoe:       "95e859f07b27077c8d6cc5fb9753e9c57731f8775edebbd3993c39b18a20d318"
    sha256 arm64_sequoia:     "5a28ebde225c504d680c7002e8dc8c5532b1462c4d6fb7ce0234bd55fa3cc2f5"
    sha256 arm64_linux:       "95d59ce64509964f0e2ce8f1c674e202626ff27e170451b478b87d96e4d0cbee"
    sha256 x86_64_linux:      "da235d4af17c2ca16ea7ecfb20458095c9c913b7355025137e9176b3555ffbe0"
  end

  depends_on "sdl2-compat"
  depends_on "sdl2_image"

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    # Use HOMEBREW_PREFIX path to get sdl2_image headers
    sdl_config = HOMEBREW_PREFIX/"bin/sdl2-config"

    system "make", "bin/brogue", "RELEASE=YES", "TERMINAL=YES", "DATADIR=#{libexec}", "SDL_CONFIG=#{sdl_config}"
    libexec.install "bin/brogue", "bin/keymap.txt", "bin/assets"

    # Use var directory to save highscores and replay files across upgrades
    (var/"brogue").mkpath
    (bin/"brogue").write <<~SHELL
      #!/bin/bash
      cd "#{var}/brogue" && exec "#{libexec}/brogue" "$@"
    SHELL
  end

  test do
    system bin/"brogue", "--version"
  end
end
