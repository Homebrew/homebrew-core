class Ttyrec < Formula
  desc "Terminal interaction recorder and player"
  homepage "http://0xcc.net/ttyrec/"
  # Upstream is only available via HTTP, so we prefer Debian's HTTPS mirror
  url "https://deb.debian.org/debian/pool/main/t/ttyrec/ttyrec_1.0.8.orig.tar.gz"
  mirror "http://0xcc.net/ttyrec/ttyrec-1.0.8.tar.gz"
  sha256 "ef5e9bf276b65bb831f9c2554cd8784bd5b4ee65353808f82b7e2aef851587ec"
  license "BSD-4-Clause"
  revision 1

  bottle do
    manifest_sha256 "9c674e4ebb9647270eb38dfa72cf35989b015acb31b02c4f35c1661ad475b610"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7bccb91351464d139b2079395a92dde828f15532b761a9a801ae21cd684ba1e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b44b170e50cd4a45a34866f55c074aa7178b26a733350d471dff58709831cf0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bc483dbae460cdc63985077a07ab767d1f3b3b2d614ef276a038a07bbaa479c"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "d151676ce6f3761eb16f59d01ebfc1504d63477695f5b5c8d178a0d5c095139a"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "8da60792e0827bc948f8f1f0ce1f4c2e223e987c62943e8d854887d2b3557de4"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "3ae3690abbab9b59cd40c4a0004f21c5277c5642484fed77c180115030fa637e"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "5538f4c65b9395dd35a7d9f975a7da59a9e9b1bc4cf09725b86d61c48755306a"
    sha256 cellar: :any_skip_relocation, sonoma:            "0e9bd8f7c2282ae05b62d8e632eca528d483830ecaadd072d8fa9de280720585"
    sha256 cellar: :any_skip_relocation, ventura:           "e9de3489dab176b7c6335e02bf2e58dbc83a31687a714af08ec3a4c4d5cd4be1"
    sha256 cellar: :any_skip_relocation, monterey:          "2e9366729fa85940745e55645c77c6f22c2ba47ad356159e5fc5564988e88e0b"
    sha256 cellar: :any_skip_relocation, big_sur:           "dc7756b323c5faf2006093ac2873d7805f5ddfc06df6bf5bcbcdd4fa70b2c328"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea3a96ddfe71319d95009cd84257f98d42a335e692aea071b9d9a718e2d58a89"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2dd1acdb4519d34c1b28fced057623dcd6457c60def91150fd042ed6be04e481"
  end

  # Last release on 2006-06-11
  deprecate! date: "2026-07-17", because: :unmaintained
  disable! date: "2027-01-17", because: :unmaintained

  conflicts_with "ovh-ttyrec", because: "both install the same binaries"

  # Fixes "ttyrec.c:209:20: error: storage size of ‘status’ isn’t known";
  # check `man 2 wait3`.
  patch :DATA

  deny_network_access!

  def install
    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    # macOS has openpty() in <util.h>
    # Reported by email to satoru@0xcc.net on 2017-12-20
    inreplace "ttyrec.c", "<libutil.h>", "<util.h>" if OS.mac?

    # openpty is a BSD function
    ENV.append_to_cflags "-DHAVE_openpty" if OS.mac?

    system "make", "CFLAGS=#{ENV.cflags}"
    bin.install %w[ttytime ttyplay ttyrec]
    man1.install Dir["*.1"]
  end

  test do
    (testpath/"test.tty").binwrite([0, 0, 4].pack("V3") + "test" + [9, 0, 3].pack("V3") + "end")

    assert_equal "9\ttest.tty", shell_output("#{bin}/ttytime test.tty").strip
  end
end

__END__
--- a/ttyrec.c
+++ b/ttyrec.c
@@ -203,11 +203,7 @@ doinput()
 void
 finish()
 {
-#if defined(SVR4)
 	int status;
-#else /* !SVR4 */
-	union wait status;
-#endif /* !SVR4 */
 	register int pid;
 	register int die = 0;
 
