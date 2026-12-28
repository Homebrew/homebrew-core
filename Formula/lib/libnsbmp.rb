class Libnsbmp < Formula
  desc "Decoding library for BMP and ICO image file formats"
  homepage "https://www.netsurf-browser.org/projects/libnsbmp/"
  url "https://download.netsurf-browser.org/libs/releases/libnsbmp-0.1.8-src.tar.gz"
  sha256 "9f024c8ce883958d1c7c6bb176298d5107325bbd6ae4c2754ee87e8d0619b905"
  license "MIT"

  livecheck do
    url :homepage
    regex(/href=.*?libnsbmp[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "fddc2f4612bcadcb0eceeb8bb89da39d4ab536aec84897fcd86859f277d083d2"
    sha256 cellar: :any, arm64_golden_gate: "4149677edb5214a2a16f9eafe8e08ff371f99a91f3d418476edfee47f8602759"
    sha256 cellar: :any, arm64_tahoe:       "65d0c481a49f39e92ac369396163f1ad5b9388f44e59f1f7033ed3ed96f76a6e"
    sha256 cellar: :any, arm64_sequoia:     "9467183784b595cf489cef53b01fa89b6d56ad196c535443cd80e2c2aa792b39"
    sha256 cellar: :any, arm64_linux:       "ad91f65794597eaa4aa91c939b93bb87f5da056d6f6a5c0649c3af5dfe1abe93"
    sha256 cellar: :any, x86_64_linux:      "642b29a7694ec5ea27d3658a54d9fcf1f305113e733f6f32d25fdefb846ce05b"
  end

  depends_on "netsurf-buildsystem" => :build

  deny_network_access!

  def install
    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
    system "make", "install", "COMPONENT_TYPE=lib-static", *args

    # Also include an example, for use in test block
    inreplace "test/decode_bmp.c", "\"../include/libnsbmp.h\"", "<libnsbmp.h>"
    pkgshare.install "test/decode_ico.c"
  end

  test do
    system ENV.cc, pkgshare/"decode_ico.c", "-I#{include}", "-L#{lib}", "-lnsbmp", "-o", "decode_ico"

    expected_output = <<~EOS
      P7
      # #{test_fixtures("test.ico")}
      WIDTH 8
      HEIGHT 8
      DEPTH 4
      MAXVAL 255
      TUPLTYPE RGB_ALPHA
      ENDHDR
    EOS

    # Image is 8 x 8 = 64 px of pure blue, expressed as RGBA
    expected_output = expected_output.bytes + ([0, 0, 255, 255] * 64)
    assert_equal expected_output, shell_output("#{testpath}/decode_ico #{test_fixtures("test.ico")}").bytes
  end
end
