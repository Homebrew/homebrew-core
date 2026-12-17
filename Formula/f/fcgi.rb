class Fcgi < Formula
  desc "Protocol for interfacing interactive programs with a web server"
  # Last known good original homepage: https://web.archive.org/web/20080906064558/www.fastcgi.com/
  homepage "https://fastcgi-archives.github.io/"
  url "https://github.com/FastCGI-Archives/fcgi2/archive/refs/tags/2.4.11.tar.gz"
  sha256 "2dadc907f5e47ee250d4c62900bd2c42a1e568a99b6afaa7f8a971cd17480a25"
  license "OML"
  compatibility_version 1

  bottle do
    manifest_sha256 "56752606158da005b9fc5368408c8551d58dc82e94e94971a3a4f1b0f2e7051c"
    sha256 cellar: :any, arm64_golden_gate: "816c54b8e8c9e03d7f22c91ce723f5a1f40ff72effc68ea0d81e236bc0fae9a2"
    sha256 cellar: :any, arm64_tahoe:       "4f6cbd05f6d14d2b325f81a6120c375b119617ceff607d702fbcbff058e292ea"
    sha256 cellar: :any, arm64_sequoia:     "82271555abbd4745f5a485b5507af48b147d8d5f0cb32df51a9f9184b991957d"
    sha256 cellar: :any, arm64_linux:       "23438628d06abe4a7a60b94f8c84f9cdbbb98a1837b12383b93c86a3554b4440"
    sha256 cellar: :any, x86_64_linux:      "ef441037e6af1a3e20c011c18399c858ec1414e9829c4758cd7cf3f11452d7e8"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-debug", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    (testpath/"testfile.c").write <<~C
      #include "fcgi_stdio.h"
      #include <stdlib.h>
      int count = 0;
      int main(void){
        while (FCGI_Accept() >= 0){
        printf("Request number %d running on host %s", ++count, getenv("SERVER_HOSTNAME"));}}
    C
    system ENV.cc, "testfile.c", "-L#{lib}", "-lfcgi", "-o", "testfile"
    assert_match "Request number 1 running on host", shell_output("./testfile")
  end
end
