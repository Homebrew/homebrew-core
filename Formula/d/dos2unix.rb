class Dos2unix < Formula
  desc "Convert text between DOS, UNIX, and Mac formats"
  homepage "https://waterlander.net/dos2unix/"
  url "https://waterlander.net/dos2unix/files/dos2unix-7.5.8.tar.gz"
  sha256 "2f45beb650f3e84c3b8ae7f284d250c270166d0e1bba5a023e1cc64e1f6c4232"
  license "BSD-2-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?dos2unix[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5f5b89d5a1ddeccd376c59a7f9e837d0a5031a17858b0cb39de9ef3ec961e40a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0063c8b61a3b817ec6e20d92b7ab7185daa1e5a41e464662ad88a1a0bfc988cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43f6fa8a16bda494bf7ddd5464d79a642ae909dde46b7e9002c4d83f4650341a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f56e19e6bcaf5b1089e25d3e83270c9e74d9b18b846589689b42d706ba5bb4f"
    sha256 cellar: :any,                 arm64_linux:       "b9499b927cd65a5ebd93c170ed294737559336f15c90c5916c6fdd2dd97fbc75"
    sha256 cellar: :any,                 x86_64_linux:      "e52dd6fa8b6148f3b2950bd818286b8c242020af157b10ee6d8844c14292b665"
  end

  deny_network_access!

  def install
    args = %W[
      prefix=#{prefix}
      CC=#{ENV.cc}
      CPP=#{ENV.cc}
      CFLAGS=#{ENV.cflags}
      ENABLE_NLS=
      install
    ]

    system "make", *args
  end

  test do
    # write a file with lf
    test_file = testpath/"test.txt"
    test_file.write "foo\nbar\n"

    # unix2mac: convert lf to cr
    system bin/"unix2mac", test_file
    assert_equal "foo\rbar\r", test_file.read

    # mac2unix: convert cr to lf
    system bin/"mac2unix", test_file
    assert_equal "foo\nbar\n", test_file.read

    # unix2dos: convert lf to cr+lf
    system bin/"unix2dos", test_file
    assert_equal "foo\r\nbar\r\n", test_file.read

    # dos2unix: convert cr+lf to lf
    system bin/"dos2unix", test_file
    assert_equal "foo\nbar\n", test_file.read
  end
end
