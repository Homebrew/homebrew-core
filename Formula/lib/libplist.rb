class Libplist < Formula
  desc "Library for Apple Binary- and XML-Property Lists"
  homepage "https://libimobiledevice.org/"
  url "https://github.com/libimobiledevice/libplist/releases/download/2.9.0/libplist-2.9.0.tar.bz2"
  sha256 "4319a1c0941d8f6613246d107943a153b54cc0cfc55ae40ab735a1fe253b915e"
  license "LGPL-2.1-or-later"
  compatibility_version 2
  head "https://github.com/libimobiledevice/libplist.git", branch: "master"

  bottle do
    manifest_sha256 "0499ce094baf8f4b315878521180073f39c2f5e7dc05f1d8b84613fc64e6591a"
    sha256 cellar: :any, arm64_golden_gate: "a4db7e31ae04ba91f073b718b46d3d2806d8c817b91e833332513bf9f12e7b00"
    sha256 cellar: :any, arm64_tahoe:       "d1642033fb826c1c05b7e0e6a2304cd2b6e5a430981ec53a6ce8cadef2af10c0"
    sha256 cellar: :any, arm64_sequoia:     "f28f6414165c35d958ba7e97cd74fbce29fa03a7588f5d58cd80158a8887d8e5"
    sha256 cellar: :any, arm64_linux:       "b73dadc92a09364dd5ccdcf0697a3a8442671405b100af562eb1f9a1d914ec47"
    sha256 cellar: :any, x86_64_linux:      "0673139757668aecbd679d22ce0773b4e537c2cac7b90ad32211204848cbbfab"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  deny_network_access!

  def install
    ENV.deparallelize

    args = %w[
      --disable-silent-rules
      --without-cython
    ]

    system "./autogen.sh", *args, *std_configure_args if build.head?
    system "./configure", *args, *std_configure_args if build.stable?
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.plist").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>Label</key>
        <string>test</string>
        <key>ProgramArguments</key>
        <array>
          <string>/bin/echo</string>
        </array>
      </dict>
      </plist>
    XML
    system bin/"plistutil", "-i", "test.plist", "-o", "test_binary.plist"
    assert_path_exists testpath/"test_binary.plist", "Failed to create converted plist!"
  end
end
