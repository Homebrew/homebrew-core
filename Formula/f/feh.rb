class Feh < Formula
  desc "X11 image viewer"
  homepage "https://feh.finalrewind.org/"
  url "https://feh.finalrewind.org/feh-3.14.tar.bz2"
  sha256 "18d720b19b71f1c37fa730d73ae5fca00887266c75865fd4023c5a1226e42fa7"
  license "MIT-feh"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?feh[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "df93f13b49167c667c6815893a78722215c0c5eb922e8489c25cce106715a786"
    sha256 arm64_golden_gate: "6e77fae245a94f5c7102e7842cdc2bfc3bfe7b9ac8a6b4f949150e4cd1e8f16f"
    sha256 arm64_tahoe:       "cabd1afd6da3c21b6127c88e3ddcc3f6f5514445edfd9ee1a0f3f8c5b307d11b"
    sha256 arm64_sequoia:     "c4124d539edf4184bb84705eaa2804c519d1e32ba31253c17c543d73d500c506"
    sha256 arm64_linux:       "e04e1d621c118d09e9cb3eabf388c334e6ecbc325c4f081539d961e09ab98f6f"
    sha256 x86_64_linux:      "82b4fbdd936a1b990e858e0d7f758173b67b7368a2c0ac5a7da347997be95c17"
  end

  depends_on "imlib2"
  depends_on "libexif"
  depends_on "libpng"
  depends_on "libx11"
  depends_on "libxinerama"
  depends_on "libxt"

  uses_from_macos "curl"

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}", "verscmp=0", "exif=1"
    system "make", "PREFIX=#{prefix}", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/feh -v")
  end
end
