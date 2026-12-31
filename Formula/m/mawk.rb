class Mawk < Formula
  desc "Interpreter for the AWK Programming Language"
  homepage "https://invisible-island.net/mawk/"
  url "https://invisible-mirror.net/archives/mawk/mawk-1.3.4-20261231.tgz"
  sha256 "b6bc8ed4d861c33b7463f5c3d54bba4792c3d0e58817735802c54e9ee5b5f7fd"
  license "GPL-2.0-only"

  livecheck do
    url "https://invisible-mirror.net/archives/mawk/?C=M&O=D"
    regex(/href=.*?mawk[._-]v?(\d+(?:\.\d+)+(?:-\d+)?)\.t/i)
  end

  bottle do
    manifest_sha256 "76fd98cd6ce5a0d47bed9acebc9cbaae0b3685afb3f651f3e4bc8a1067f8d439"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "663c1689c5d2172bcbc77f997f7bf9fc6d083141dcf7eab6138876d66375d6c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "978c8d69981e8aea56c876252f79a3b9745e3ce4c3d66d793f2546fced368994"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06d7b7085e6898a86b0af28489def738e63c4bf8cafcdc646ac0e5bad54feb0e"
    sha256 cellar: :any,                 arm64_linux:       "bb62055cc72fc73c0393338a31783f627cdb04f71b85cd4d4b66270c5bf4644e"
    sha256 cellar: :any,                 x86_64_linux:      "6b792fe312566bdfc0af6e3f98eff4f84cb825bf9156288cd28807b2ba102182"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-debug",
                          "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--disable-silent-rules",
                          "--with-readline=/usr/lib",
                          "--mandir=#{man}"
    system "make", "install"
  end

  test do
    mawk_expr = '/^mawk / {printf("%s-%s", $2, $3)}'
    ver_out = pipe_output("#{bin}/mawk '#{mawk_expr}'", shell_output("#{bin}/mawk -W version 2>&1"))
    assert_equal version.to_s, ver_out
  end
end
