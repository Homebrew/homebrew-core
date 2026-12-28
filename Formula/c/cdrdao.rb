class Cdrdao < Formula
  desc "Record CDs in Disk-At-Once mode"
  homepage "https://cdrdao.sourceforge.net/"
  url "https://github.com/cdrdao/cdrdao/archive/refs/tags/rel_1_3_0.tar.gz"
  sha256 "dfd0ad53ddc2c16f4e68ac34357ab0205c2f5a121cefac392601700fdc4054c8"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^rel[._-]v?(\d+(?:[._]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.tr("_", ".") }
    end
  end

  bottle do
    manifest_sha256 "a36627dfd12191341e384eec99db39e92fd73bee1c9137d0d48f063f51f348ad"
    sha256 arm64_golden_gate: "b0c4e8d8e29c974d737170fb287268c60801cf69ad60d0ed99bfcd5e3249f0b9"
    sha256 arm64_tahoe:       "b2caa861d3e816920776bbf118f390d329ae5f7cceb89dc49a6a895d3df70d91"
    sha256 arm64_sequoia:     "afd3d035480242586cdcd36f7a8d5198deb819395dbc927daf53f59605740708"
    sha256 arm64_linux:       "1d20def89b74e2c29208ce9393512fabd95008bc274c68833e5f43f3b2701373"
    sha256 x86_64_linux:      "727cf8cf0c11fa9f1256f4ad45d31133d7ccd42fff688c65baee405e887d147b"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "lame"
  depends_on "libao"
  depends_on "libvorbis"
  depends_on "mad"

  deny_network_access!

  def install
    # Older Apple Clang rejects narrowing a 1-bit bit-field to `bool` in `dao/cdrdao.cc`
    ENV.append_to_cflags "-Wno-c++11-narrowing" if OS.mac? && DevelopmentTools.clang_build_version < 2100

    system "./autogen.sh"
    system "./configure", "--mandir=#{man}", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "ERROR: No device specified, no default device found.",
     shell_output("#{bin}/cdrdao drive-info 2>&1", 1)
  end
end
