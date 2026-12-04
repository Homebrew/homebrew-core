class Xz < Formula
  desc "General-purpose data compression with high compression ratio"
  homepage "https://tukaani.org/xz/"
  url "https://github.com/tukaani-project/xz/releases/download/v5.8.5/xz-5.8.5.tar.gz"
  mirror "https://downloads.sourceforge.net/project/lzmautils/xz-5.8.5.tar.gz"
  mirror "http://downloads.sourceforge.net/project/lzmautils/xz-5.8.5.tar.gz"
  sha256 "7393bd41ebac79c9817547f27b599a55db5574978f5902453f5a9e6665fec789"
  license all_of: [
    "0BSD",
    "GPL-2.0-or-later",
  ]
  version_scheme 1
  compatibility_version 1

  bottle do
    manifest_sha256 "a3e564de442172399d328bae3ed2f853edd2c504e64dcfc3baa6e6b8b29d1c6a"
    sha256 cellar: :any, arm64_golden_gate: "39fe47cad9e769942d14213adb4a58823a6b71670563a2a4b3d1434f315e222f"
    sha256 cellar: :any, arm64_tahoe:       "58830f1135725271937d2a70246d6dfc63dc87212a55d0722709798f9a12686a"
    sha256 cellar: :any, arm64_sequoia:     "b0519a63e2489668884ccf7260a35a8357f65c72b44659ef993f424bcdd428bd"
    sha256 cellar: :any, arm64_linux:       "261e036ddd1634931d5fb0bc3a4a14b761c0e65e34afae711940f9fa58277cfe"
    sha256 cellar: :any, x86_64_linux:      "60fa9e09e59eef224c09287035db7e09c36820b8bf876cf4d6ac8657541de4e3"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", "--disable-nls", *std_configure_args
    system "make", "check"
    system "make", "install"
  end

  test do
    path = testpath/"data.txt"
    original_contents = "." * 1000
    path.write original_contents

    # compress: data.txt -> data.txt.xz
    system bin/"xz", path
    refute_path_exists path

    # decompress: data.txt.xz -> data.txt
    system bin/"xz", "-d", "#{path}.xz"
    assert_equal original_contents, path.read
  end
end
