class LibimobiledeviceGlue < Formula
  desc "Library with common system API code for libimobiledevice projects"
  homepage "https://libimobiledevice.org/"
  url "https://github.com/libimobiledevice/libimobiledevice-glue/releases/download/1.4.0/libimobiledevice-glue-1.4.0.tar.bz2"
  sha256 "45904c8efa24e94f2dec1a13bb157daf894c76719d791b9ec12767eb1487a23b"
  license "LGPL-2.1-or-later"
  compatibility_version 1
  head "https://github.com/libimobiledevice/libimobiledevice-glue.git", branch: "master"

  bottle do
    manifest_sha256 "d2849e83a9b13ad92162157669fbf9333e23d76bd84756fa5029e0b2f364b73a"
    sha256 cellar: :any, arm64_golden_gate: "0af6c04a3487181833e5abbe9f07d41d1fbcedc8cdb164bae2060752667a003c"
    sha256 cellar: :any, arm64_tahoe:       "722e52d8cab17f72272c7cec533ad2fe73b45770112ffdc4170dc538d12b4b92"
    sha256 cellar: :any, arm64_sequoia:     "e887ee00853a776716df0ac65ec97e2e8a63a3c29e245bd86210f960694c29f2"
    sha256 cellar: :any, arm64_linux:       "e25956604bcef4556bc81eb49c7c3b9f644ca0fbb2e7483722bdca5a454b4a1f"
    sha256 cellar: :any, x86_64_linux:      "54404455520b5d4fff44e094cae7c1eb14454985fb3a586af8105309c79ace84"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "libplist"

  deny_network_access!

  def install
    configure = build.head? ? "./autogen.sh" : "./configure"
    system configure, "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include "libimobiledevice-glue/utils.h"

      int main(int argc, char* argv[]) {
        char *uuid = generate_uuid();
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-limobiledevice-glue-1.0", "-o", "test"
    system "./test"
  end
end
