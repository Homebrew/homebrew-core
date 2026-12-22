class Xterm < Formula
  desc "Terminal emulator for the X Window System"
  homepage "https://invisible-island.net/xterm/"
  url "https://invisible-mirror.net/archives/xterm/xterm-415.tgz"
  mirror "https://deb.debian.org/debian/pool/main/x/xterm/xterm_415.orig.tar.gz"
  sha256 "e49e735169ce84f1f9e389f5e84862740f0cc98711bb81f6b9260e41990bd989"
  license all_of: ["X11", "HPND"]
  compatibility_version 1

  livecheck do
    url "https://invisible-mirror.net/archives/xterm/"
    regex(/href=.*?xterm[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "fac8f45a03d3e578a253d3ac1999b23125d3a78a7a67001fbaefe481d2805425"
    sha256 arm64_golden_gate: "e2f2480b21a5e53c7ae8e1598d4dec49d9051f420d6c7f5f35d98f370d08ecfd"
    sha256 arm64_tahoe:       "364d6e56d79fdc963b0ea0b29ead69bd5fac9ca964122b45a230285370d89e06"
    sha256 arm64_sequoia:     "4ff2726a445ddb5fd1d5e2258a3f304b10c94e80db423dd7ea012adf4eaf1428"
    sha256 arm64_linux:       "7669225169d17d92e0699023e0699a74a9ebc9366315b04b4a755d8bc080c8a4"
    sha256 x86_64_linux:      "117fa67856a9d23d769ee315c83b4abdcf7c218f50f32df7456d2938fc277f14"
  end

  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "libice"
  depends_on "libx11"
  depends_on "libxaw"
  depends_on "libxext"
  depends_on "libxft"
  depends_on "libxinerama"
  depends_on "libxmu"
  depends_on "libxpm"
  depends_on "libxt"

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    %w[koi8rxterm resize uxterm xterm].each do |exe|
      assert_path_exists bin/exe
      assert_predicate bin/exe, :executable?
    end
  end
end
