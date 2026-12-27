class MediaInfo < Formula
  desc "Unified display of technical and tag data for audio/video"
  homepage "https://mediaarea.net/"
  url "https://mediaarea.net/download/source/mediainfo/26.12/mediainfo_26.12.tar.xz"
  sha256 "d6861f5d30b3d55a57a08b1e194438c4a5e3f057320deaf88667ab78d2f481e2"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/MediaArea/MediaInfo.git", branch: "master"

  livecheck do
    url "https://mediaarea.net/en/MediaInfo/Download/Source"
    regex(/href=.*?mediainfo[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "24ee7be2c9a7c2f68a7f5522eb49cbf782fa4de14f046d9be1f8bfa372e74187"
    sha256 cellar: :any, arm64_golden_gate: "1d9165536a0acaa2e4eb0fc16405d673e9d1cb6cc3ca0aa5cabaefa0b04bffea"
    sha256 cellar: :any, arm64_tahoe:       "d5393a89302052021afc26b546d61fad3ceecb84c51deb326b555d378f1baeea"
    sha256 cellar: :any, arm64_sequoia:     "57ba24fe571f18268381fe93c96cc8ab0d11910f53d54923843cf890b5e912a5"
    sha256 cellar: :any, arm64_linux:       "100f0a637d616c9744e4a46b650a7ad5cee014b404a86f1f37c9bd65a71f619b"
    sha256 cellar: :any, x86_64_linux:      "b0b12479d86a2c39159fecc1c4c7ea0d14b0c1611e74d3fd2f28dc2d2a1a5f3f"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libmediainfo"
  depends_on "libzen"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    cd "Project/GNU/CLI" do
      system "autoreconf", "--force", "--install", "--verbose"
      system "./configure", *std_configure_args
      system "make", "install"
    end
  end

  test do
    output = shell_output("#{bin}/mediainfo #{test_fixtures("test.mp3")}")
    assert_match <<~EOS, output
      General
      Complete name                            : #{test_fixtures("test.mp3")}
      Format                                   : MPEG Audio
    EOS

    assert_match version.to_s, shell_output("#{bin}/mediainfo --Version")
  end
end
