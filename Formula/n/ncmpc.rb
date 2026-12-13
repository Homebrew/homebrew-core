class Ncmpc < Formula
  desc "Curses Music Player Daemon (MPD) client"
  homepage "https://www.musicpd.org/clients/ncmpc/"
  url "https://www.musicpd.org/download/ncmpc/0/ncmpc-0.56.tar.xz"
  sha256 "89e5b4171bf7538bbbc9de1a610b6f418786d0be5673730fc00da4d86ace5719"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://www.musicpd.org/download/ncmpc/0/"
    regex(/href=.*?ncmpc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "223abf8630f08f940a354c1efda3f3521d6648abc9bc28294986567ee70919c1"
    sha256 arm64_golden_gate: "efe4a472f0f51e795ac2ff1f86ba62b62e590c3d47e56d42c4895f968ee04cfa"
    sha256 arm64_tahoe:       "50b9f4b0b12089c7dc3748ee851f11838b820b58739df8a7d701ea1511e93b9b"
    sha256 arm64_sequoia:     "4a1ae0878220803b30bff6fd84299894aea62b57c518c23fc67c17d13aefca7f"
    sha256 arm64_linux:       "fde26a9338adc56255f6871ebab1dd32b4d1dc8d9940e90d769eca858fdd7a94"
    sha256 x86_64_linux:      "57fa60e4b0c0aa6057b69bac23edf45baaa1f296df86850ca174a803db35ebfd"
  end

  depends_on "boost" => :build
  depends_on "gettext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "fmt"
  depends_on "libmpdclient"
  depends_on "pcre2"

  uses_from_macos "ncurses"

  on_macos do
    depends_on "gettext"
    depends_on "llvm" if DevelopmentTools.clang_build_version <= 1500

    # Fixes: error: use of undeclared identifier 'strcoll_l'
    patch do
      url "https://github.com/MusicPlayerDaemon/ncmpc/commit/af478b5ba2447592c640c5b7f86c47d9a412c639.patch?full_index=1"
      sha256 "193f6c3192ba39974a2f1ef4935c623d58e0614f9978b2e6545c6231fd5ffdb5"
      type :unofficial
      resolves "https://github.com/MusicPlayerDaemon/ncmpc/pull/160"
    end
  end

  fails_with :clang do
    build 1500
    cause "Requires C++20"
  end

  fails_with :gcc do
    version "9"
    cause "Requires C++20"
  end

  deny_network_access!

  def install
    # Apple Clang 16 rejects `constexpr` with `reinterpret_cast` (P2448 needs LLVM 17), e.g. GetSteadyPart()
    ENV.append "CXXFLAGS", "-Wno-invalid-constexpr" if OS.mac? && DevelopmentTools.clang_build_version < 1700

    system "meson", "setup", "build", "-Dcolors=false", "-Dnls=enabled", "-Dregex=enabled", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match "Key configuration screen", shell_output("#{bin}/ncmpc --dump-keys")
    assert_match version.to_s, shell_output("#{bin}/ncmpc --version")
  end
end
