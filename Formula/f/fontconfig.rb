class Fontconfig < Formula
  desc "XML-based font configuration API for X Windows"
  # Use the release tarball, as the checksum of the auto-generated archive is not stable
  # ref: https://gitlab.freedesktop.org/freedesktop/freedesktop/-/work_items/4985
  homepage "https://wiki.freedesktop.org/Software/fontconfig/"
  url "https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/2.19.0/fontconfig-2.19.0.tar.xz"
  sha256 "726aa8ef573c08ae3a721ed537dea45070bd23f531b369a5b65034f4e3553227"
  license all_of: [
    "HPND-sell-variant",
    "Unicode-3.0",        # fc-case/CaseFolding.txt
    "MIT-Modern-Variant", # src/fcatomic.h, src/fcmutex.h
    "MIT",                # src/fcfoundry.h
    :public_domain,       # src/fcmd5.h, src/ftglue.[ch]
  ]
  compatibility_version 1
  head "https://gitlab.freedesktop.org/fontconfig/fontconfig.git", branch: "main"

  livecheck do
    url :head
    regex(/v?(\d+\.\d+\.(?:\d|[0-8]\d+))/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "3d230254db604e311612c624a169192a720b1b003d719cc49b3225b97ebe95b2"
    sha256 arm64_golden_gate: "bfc5035207cdc8a5bbae89cad5916f60e7ddf639df58c74979d7069a909ac764"
    sha256 arm64_tahoe:       "30769fca6914a41cc1d2803e098da07b39c605613965567e6c262c79bada128f"
    sha256 arm64_sequoia:     "083daa6aa2c348f4c1267b298175b0c97254a1fce34d081a8652ecc1a215c20e"
    sha256 arm64_linux:       "c741981cc1f22d0a1acc09599199a2312cd3c5a5beda2be53d34a572ea299f55"
    sha256 x86_64_linux:      "9a1af738d2a20c690f7e0412b729da10b9427f16a653cda1846783951d5bca44"
  end

  depends_on "gettext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "freetype"

  uses_from_macos "gperf" => :build
  uses_from_macos "python" => :build
  uses_from_macos "expat"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    args = %W[
      --default-library=both
      --localstatedir=#{var}
      --sysconfdir=#{etc}
      -Ddoc=disabled
      -Dtests=disabled
      -Dtools=enabled
      -Dcache-build=disabled
      -Dadditional-fonts-dirs=no
    ]

    # Cannot use default dirs on macOS due to fc-cache recursing unnecessary directories
    # Issue ref: https://gitlab.freedesktop.org/fontconfig/fontconfig/-/work_items/547
    if OS.mac?
      font_dirs = %w[
        /System/Library/Fonts
        /Library/Fonts
        ~/Library/Fonts
      ]
      font_dirs << Dir["/System/Library/Assets{,V2}/com_apple_MobileAsset_Font*"].max

      args << "-Ddefault-fonts-dirs=#{font_dirs}"
    end

    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  post_install_steps do
    # Clear the caches instead of using `--force`, which adds a two second sleep
    remove "cache/fontconfig/*.cache-*", base: :var
    run "fc-cache", args: ["--verbose"], base: :bin
  end

  test do
    system bin/"fc-list"
  end
end
