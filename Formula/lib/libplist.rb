class Libplist < Formula
  desc "Library for Apple Binary- and XML-Property Lists"
  homepage "https://libimobiledevice.org/"
  url "https://github.com/libimobiledevice/libplist/releases/download/2.9.1/libplist-2.9.1.tar.bz2"
  sha256 "6ce6f44bcf2127399c3613ecdb79691f3ec71692ce8e8938f1bee9420b8bd355"
  license "LGPL-2.1-or-later"
  compatibility_version 2
  head "https://github.com/libimobiledevice/libplist.git", branch: "master"

  bottle do
    manifest_sha256 "ff6f1cd39a6c491b532517d12cdbd065353e5960187825bc3bac7f1a7a36179b"
    sha256 cellar: :any, arm64_golden_gate: "ac11c03095c147ae098c44d7465c90191517de44079ff171cd80f9ee9e400946"
    sha256 cellar: :any, arm64_tahoe:       "68edea04d09fa1579155b20bb3cc4392ff21f44efa84d3eb98c88b74a60103c5"
    sha256 cellar: :any, arm64_sequoia:     "9f9c83f70c79b328b54b1a2bb67b203d6b5d8a3a5f7f75132df3277a47f03a45"
    sha256 cellar: :any, arm64_linux:       "0d8b46b30564192307d1d78d026af0568c0c55802349b5c084329d2aab3f7db7"
    sha256 cellar: :any, x86_64_linux:      "2739be1a121b4fec9ed1d5ae2d00e901ff97cc760f0c2bbf7f8c9bbe9472eefc"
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
