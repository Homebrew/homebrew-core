class Bgpq3 < Formula
  desc "BGP filtering automation for Cisco, Juniper, BIRD and OpenBGPD routers"
  homepage "http://snar.spb.ru/prog/bgpq3/"
  url "https://github.com/snar/bgpq3/archive/refs/tags/v0.1.39.tar.gz"
  sha256 "662bda05420a597489d17d3349ba425324b0e663b1057156839f29410d1d0ca3"
  license "BSD-2-Clause"
  head "https://github.com/snar/bgpq3.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0a1fa3f5275c49436ce9a5ffc3dfdc958843dd19d28be9ef9a47d3908f04e3e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3695be029c484a0aa237e33d898693e1f41bf0fecb10ab13366a788c2351bf16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40a19c11438b14c9e01982478fe3d13bd6541e3feae755cda4e9d93842ce7250"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4a5587cc43a64df7315dd4c3045235fd163d036aecf7dee181b0f198b44f510"
    sha256 cellar: :any,                 arm64_linux:       "d9e3952262221380ed1a0c05353f5fd02d0d5c323e515056c6b21df70014b2af"
    sha256 cellar: :any,                 x86_64_linux:      "586a367955bd8a1f84e522229c6d81c8e37d9da1ac85c70c05ed82d309461474"
  end

  # Makefile: upstream has been informed of the patch through email (multiple
  # times) but no plans yet to incorporate it https://github.com/snar/bgpq3/pull/2
  # there was discussion about this patch for 0.1.18 and 0.1.19 as well
  patch :DATA

  allow_network_access! :test

  def install
    system "./configure", "--prefix=#{prefix}", "--mandir=#{man}"
    system "make", "install"
  end

  test do
    system bin/"bgpq3", "AS-ANY"
  end
end

__END__
--- a/Makefile.in
+++ b/Makefile.in
@@ -32,8 +32,8 @@
 install: bgpq3
 	if test ! -d @bindir@ ; then mkdir -p @bindir@ ; fi
 	${INSTALL} -c -s -m 755 bgpq3 @bindir@
-	if test ! -d @prefix@/man/man8 ; then mkdir -p @prefix@/man/man8 ; fi
-	${INSTALL} -m 644 bgpq3.8 @prefix@/man/man8
+	if test ! -d @mandir@/man8 ; then mkdir -p @mandir@/man8 ; fi
+	${INSTALL} -m 644 bgpq3.8 @mandir@/man8

 depend:
 	makedepend -- $(CFLAGS) -- $(SRCS)
