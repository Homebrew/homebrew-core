class SoxNg < Formula
  desc "Sound eXchange NG"
  homepage "https://codeberg.org/sox_ng/sox_ng"
  url "https://codeberg.org/sox_ng/sox_ng/releases/download/sox_ng-14.9.0.2/sox_ng-14.9.0.2.tar.gz"
  sha256 "f78eba14ef4efb2f10cdf9bfff3ea6bc192f34879881a4baa5158dc89d0a8d58"
  license "GPL-2.0-only"
  compatibility_version 1
  head "https://codeberg.org/sox_ng/sox_ng.git", branch: "main"

  livecheck do
    url :stable
    regex(/^sox_ng[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "593ccfd64dfb2505fbaf989cd7713e1e770a7def3b5e68c47a88940c5fd5d00d"
    sha256 cellar: :any, arm64_golden_gate: "72bc3bf87076059d24b393cdc2f6e1cc15d3c643f4264dea04f1d5827388d38c"
    sha256 cellar: :any, arm64_tahoe:       "8d7073332f29900620f866f2a3471b477aad071a9d2a07f7355c82aedd6536e6"
    sha256 cellar: :any, arm64_sequoia:     "9b7b2124830b333d4036c6c8aa53cc33a22aaf76070a6c515c2d63c06e06e252"
    sha256 cellar: :any, arm64_linux:       "1aa3d82b91d3d82b817018e43a4523f5f3f1ee6912048bd54e24be17d5211110"
    sha256 cellar: :any, x86_64_linux:      "afdd71599bf31869c9a035d65524429c6d438c79d7ea33aae4767c6d68a16ee4"
  end

  depends_on "pkgconf" => :build
  depends_on "flac"
  depends_on "lame"
  depends_on "libogg"
  depends_on "libpng"
  depends_on "libsndfile"
  depends_on "libvorbis"
  depends_on "mad"
  depends_on "opusfile"
  depends_on "wavpack"

  on_macos do
    depends_on "opus"
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "sox", because: "both install `play`, `rec`, `sox`, `soxi` binaries"

  deny_network_access!

  def install
    args = %w[--enable-replace]
    args << "--with-alsa" if OS.linux?

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    input = testpath/"test.wav"
    output = testpath/"concatenated.wav"
    cp test_fixtures("test.wav"), input
    system bin/"sox", input, input, output
    assert_path_exists output
  end
end
