class Mpg123 < Formula
  desc "MP3 player for Linux and UNIX"
  homepage "https://www.mpg123.de/"
  url "https://www.mpg123.de/download/mpg123-1.34.1.tar.bz2"
  mirror "https://downloads.sourceforge.net/project/mpg123/mpg123/1.34.1/mpg123-1.34.1.tar.bz2"
  sha256 "e96ff1978a60511fa2e23c06bcd056d81f57e2a11de7d3dcbbaca71975fcb0ad"
  license "LGPL-2.1-only"
  compatibility_version 1

  livecheck do
    url "https://www.mpg123.de/download/"
    regex(/href=.*?mpg123[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ac6b282c627fdb02326c6237df0f177fcc1b3956761ba58bef4c1c4224f03c08"
    sha256 arm64_golden_gate: "9e92bea2c853df986a3af8a7159883e3107012f73735df9ddaac1b0319d2f075"
    sha256 arm64_tahoe:       "6fac7e89b89b4c9d6046b6923751892975aa1279e26a8deb584c1e4da15713b8"
    sha256 arm64_sequoia:     "a0f12daef990274b124d0be8119ef9383e5645f53759ca0cec6204bf06a21756"
    sha256 arm64_linux:       "19027f8ac00eb83d1fd609e4fbf7916596a810a4d9bdc908c831b802ec5bec8a"
    sha256 x86_64_linux:      "8bfb11fb646da13e259906eb389ac9f7ccc2b1809ef4e3d9ccd2a8eba50d7762"
  end

  deny_network_access!

  def install
    args = %w[
      --with-module-suffix=.so
      --enable-static
    ]

    args << "--with-default-audio=coreaudio" if OS.mac?

    args << if Hardware::CPU.arm?
      "--with-cpu=aarch64"
    else
      "--with-cpu=x86-64"
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"mpg123", "--test", test_fixtures("test.mp3")
  end
end
