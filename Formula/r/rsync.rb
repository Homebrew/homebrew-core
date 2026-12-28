class Rsync < Formula
  desc "Utility that provides fast incremental file transfer"
  homepage "https://rsync.samba.org/"
  url "https://github.com/RsyncProject/rsync/releases/download/v3.5.3/rsync-3.5.3.tar.gz"
  mirror "https://rsync.samba.org/ftp/rsync/rsync-3.5.3.tar.gz"
  sha256 "5e7bf581746e89bceb8f07ee0737e8e507ce8502a939354a24da1411c4dc8446"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "3f95bec776fd900c5cdf1513aa816fd2de03d0838743338cbe48d9850e8ba1a1"
    sha256 cellar: :any, arm64_golden_gate: "5d8b096445153246e7bec3a29cce97ae097b830b9cd1060b2b43bfbb80c4faa0"
    sha256 cellar: :any, arm64_tahoe:       "8953bfa7328763b6d2a85bbaf9145629e1128f0bb7b70e5b8e8a8f68ee47c96e"
    sha256 cellar: :any, arm64_sequoia:     "522585f065d24d5334998634448250632374f31e200ae9edf95795e332734c26"
    sha256 cellar: :any, arm64_linux:       "76ea98d15dfe99eac0b7ba210888284224af6072187e14b47e6d499e7e1f4689"
    sha256 cellar: :any, x86_64_linux:      "28e7c125b5854779c3cf45f987ef22100bd135baa6dd115acf9f0e7b571ff8d2"
  end

  depends_on "libidn2"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "popt"
  depends_on "xxhash"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = %W[
      --with-rsyncd-conf=#{etc}/rsyncd.conf
      --with-included-popt=no
      --with-included-zlib=no
      --with-rrsync=yes
      --enable-ipv6
    ]

    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    mkdir "a"
    mkdir "b"

    ["foo\n", "bar\n", "baz\n"].each.with_index(1) do |s, index|
      (testpath/"a/#{index}.txt").write s
    end

    system bin/"rsync", "-artv", testpath/"a/", testpath/"b/"

    (1..3).each do |i|
      assert_equal (testpath/"a/#{i}.txt").read, (testpath/"b/#{i}.txt").read
    end
  end
end
