class Mkvdts2ac3 < Formula
  desc "Convert DTS audio to AC3 within a matroska file"
  homepage "https://github.com/JakeWharton/mkvdts2ac3"
  license "Apache-2.0"
  revision 3
  head "https://github.com/JakeWharton/mkvdts2ac3.git", branch: "master"

  stable do
    url "https://github.com/JakeWharton/mkvdts2ac3/archive/refs/tags/1.6.0.tar.gz"
    sha256 "f9f070c00648c1ea062ac772b160c61d1b222ad2b7d30574145bf230e9288982"

    # patch with upstream fix for newer mkvtoolnix compatibility
    # https://github.com/JakeWharton/mkvdts2ac3/commit/f5008860e7ec2cbd950a0628c979f06387bf76d0
    patch do
      file "Patches/mkvdts2ac3/1.6.0.patch"
    end
  end

  bottle do
    rebuild 1
    manifest_sha256 "9a84034dbd35b3ee11ff8b58a114f8797e7857e4676ee5fc8feaf4bddf9c6d9d"
    sha256 cellar: :any_skip_relocation, all: "a5a856ffc05eeb709725402da52d138058873ba0876d66b95106ac95e47489eb"
  end

  depends_on "ffmpeg"
  depends_on "mkvtoolnix"

  deny_network_access!

  def install
    bin.install "mkvdts2ac3.sh" => "mkvdts2ac3"
  end

  test do
    system bin/"mkvdts2ac3", "--version"
  end
end
