class Libdnet < Formula
  desc "Portable low-level networking library"
  homepage "https://github.com/ofalk/libdnet"
  url "https://github.com/ofalk/libdnet/archive/refs/tags/libdnet-1.18.3.tar.gz"
  sha256 "b5c730b607ffd304e14bf73b5472e7bc317d55d7c2a5c89e704ee141b4b645c6"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/^libdnet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c1715f67de49adb47a049aed97c1693d4a3242d2af9b5dec05da410fc5938309"
    sha256 cellar: :any, arm64_golden_gate: "43ac2909aae1080437e7ea013c8bc22b12322e599f3133307471caefde26da44"
    sha256 cellar: :any, arm64_tahoe:       "e247b6fc65d68977f63c1c66584e69f7ff806b618b5c12bc2cf8abcec217d6cd"
    sha256 cellar: :any, arm64_sequoia:     "8708ecbda332153cbacd57027d805dc8583cea1764ef0be0e0414c16ca6ebf61"
    sha256 cellar: :any, arm64_linux:       "2a56ef07c45025216e3ea3f57f7185b7f96fbafa65047744110d8c45186e2698"
    sha256 cellar: :any, x86_64_linux:      "1c39687f1f94a76c01c692b3e803de10f2622cd9d528e915b2b52edd03f9c4df"
  end

  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    system "./configure", "--disable-check", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"dnet-config", "--version"
  end
end
