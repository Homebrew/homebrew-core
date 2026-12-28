class Libogg < Formula
  desc "Ogg Bitstream Library"
  homepage "https://www.xiph.org/ogg/"
  url "https://ftp.osuosl.org/pub/xiph/releases/ogg/libogg-1.3.6.tar.gz"
  mirror "https://github.com/xiph/ogg/releases/download/v1.3.6/libogg-1.3.6.tar.gz"
  sha256 "83e6704730683d004d20e21b8f7f55dcb3383cdf84c0daedf30bde175f774638"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://gitlab.xiph.org/xiph/ogg.git", branch: "main"

  livecheck do
    url "https://ftp.osuosl.org/pub/xiph/releases/ogg/?C=M&O=D"
    regex(%r{href=(?:["']?|.*?/)libogg[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "ac9e5fcbcb74f3c3860a4a10928de09b9e29addd1ccbace8fba2e20a9fc0da7b"
    sha256 cellar: :any, arm64_golden_gate: "e54e465f4a74cd53288d4ae2dd0cbea3187580011560383d0ddf9e5c2303f6eb"
    sha256 cellar: :any, arm64_tahoe:       "c746f8d5e2c007ddd6464ac805141bdcbd6cf34601391093514510cf20b59a1a"
    sha256 cellar: :any, arm64_sequoia:     "8faeaaa84bf05b3112a89d12b1537681bc1ee814173cd683884612fd0ba4246a"
    sha256 cellar: :any, arm64_linux:       "ed3250750306bccb1b0914b708334aac3f59088afc2e34bb798b7e5ffd84deb8"
    sha256 cellar: :any, x86_64_linux:      "4eda3b8566d9e7dc559d0cabd714167c1e0b8d3f17e191f67aab21db859d46af"
  end

  depends_on "cmake" => :build

  resource "oggfile", :test do
    url "https://upload.wikimedia.org/wikipedia/commons/c/c8/Example.ogg"
    sha256 "f57b56d8aae4c847cf01224fb45293610d801cfdac43d932b5eeab1cd318182a"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", "-DINSTALL_DOCS=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    system "cmake", "-S", ".", "-B", "build-static", "-DBUILD_SHARED_LIBS=OFF", *std_cmake_args
    system "cmake", "--build", "build-static"
    lib.install "build-static/libogg.a"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <ogg/ogg.h>
      #include <stdio.h>

      int main (void) {
        ogg_sync_state oy;
        ogg_stream_state os;
        ogg_page og;
        ogg_packet op;
        char *buffer;
        int bytes;

        ogg_sync_init (&oy);

        // Read all available input to avoid broken pipe
        do {
          buffer = ogg_sync_buffer (&oy, 4096);
          bytes = fread(buffer, 1, 4096, stdin);
          ogg_sync_wrote (&oy, bytes);
        } while (bytes == 4096);

        if (ogg_sync_pageout (&oy, &og) != 1)
          return 1;
        ogg_stream_init (&os, ogg_page_serialno (&og));
        if (ogg_stream_pagein (&os, &og) < 0)
          return 1;
        if (ogg_stream_packetout (&os, &op) != 1)
         return 1;

        return 0;
      }
    C
    testpath.install resource("oggfile")
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-logg", "-o", "test"

    # Should work on an OGG file
    pipe_output("./test", (testpath/"Example.ogg").read, 0)

    # Expected to fail on a non-OGG file
    pipe_output("./test", test_fixtures("test.wav").read, 1)
  end
end
