class Squashfuse < Formula
  desc "FUSE filesystem to mount squashfs archives"
  homepage "https://github.com/vasi/squashfuse"
  url "https://github.com/vasi/squashfuse/releases/download/0.6.6/squashfuse-0.6.6.tar.gz"
  sha256 "acd45750d7bb9ca988861fab0c8bbc14f010e868a0306a5f6083cbff9b53ce33"
  license "BSD-2-Clause"

  bottle do
    manifest_sha256 "ac66ff8b12e97d9c574d1a08a0fd17a0e149525d018a743c8ae45fc29c27b190"
    sha256 cellar: :any, arm64_linux:  "dfe22365d4544e64d2637bbd5f0920445b82d23b3655d1a5f2a74c96efc5b26b"
    sha256 cellar: :any, x86_64_linux: "d8d6308e9e4fe44292b7e68fd89331722249860833887a81eea6dd8aa55615c5"
  end

  depends_on "pkgconf" => :build
  depends_on "libfuse"
  depends_on :linux # on macOS, requires closed-source macFUSE
  depends_on "lz4"
  depends_on "lzo"
  depends_on "squashfs"
  depends_on "xz"
  depends_on "zlib-ng-compat"
  depends_on "zstd"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    # Unfortunately, making/testing a squash mount requires sudo privileges, so
    # just test that squashfuse execs for now.
    output = shell_output("#{bin}/squashfuse --version 2>&1", 254)
    assert_match version.to_s, output
  end
end
