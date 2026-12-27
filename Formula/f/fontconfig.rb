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
    manifest_sha256 "f7f4eb0ad9323cc2552e011d462fb339128286b65b0e8068faf390d8537332ae"
    sha256 arm64_golden_gate: "88eb2338713194e413fd5f903e88a6e741c040fc9d4ad7b5231558891472fc83"
    sha256 arm64_tahoe:       "d2a79d8a706ee81b6e861df97099d2afc736d7ca73cb650c4d1f71a94a7ddd3c"
    sha256 arm64_sequoia:     "17a77861545a9b2edd2cf1564c9404011f77bdb6d172fb47ce210b17c5002dbc"
    sha256 arm64_linux:       "685b3e7855f7b4a24d360b4e3276b8e1ccc10bbe168477ec20b3d1b871d950f2"
    sha256 x86_64_linux:      "dd22191b7cf210b0474124cfb518c3f222389ccab6bad20282db0d421a007d75"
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
