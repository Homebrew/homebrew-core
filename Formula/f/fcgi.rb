class Fcgi < Formula
  desc "Protocol for interfacing interactive programs with a web server"
  # Last known good original homepage: https://web.archive.org/web/20080906064558/www.fastcgi.com/
  homepage "https://fastcgi-archives.github.io/"
  url "https://github.com/FastCGI-Archives/fcgi2/archive/refs/tags/2.4.11.tar.gz"
  sha256 "2dadc907f5e47ee250d4c62900bd2c42a1e568a99b6afaa7f8a971cd17480a25"
  license "OML"
  compatibility_version 1

  bottle do
    manifest_sha256 "ef330c7acda15cf4291fe3ebee9946bf18d3b8eeb6cc9e718d00de60c055febe"
    sha256 cellar: :any, arm64_golden_gate: "c17e0f3861fb58ac9eb67e07d9a402bd80ee779cd9399bfa6b0788c7f5633029"
    sha256 cellar: :any, arm64_tahoe:       "d4abe4974c1c55e0ec657f1ea8ceb36184b1454c32b13e8172122329096453c9"
    sha256 cellar: :any, arm64_sequoia:     "f7dc72c5d6304f650e49d93c193863940c200c51d20911f6145985589b39b158"
    sha256 cellar: :any, arm64_linux:       "fcde57e77b89c23373d24b46b052dbbbbd0a692d7362ffa5d6c696c8e81a4172"
    sha256 cellar: :any, x86_64_linux:      "87a938db84fe2afb235244fb75193ad822fd12af3634f133daf97d5dbc657643"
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
