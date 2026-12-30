class Liburing < Formula
  desc "Helpers to setup and teardown io_uring instances"
  homepage "https://github.com/axboe/liburing"
  # not need to check github releases, as tags are sufficient, see https://github.com/axboe/liburing/issues/1008
  url "https://github.com/axboe/liburing/archive/refs/tags/liburing-2.16.tar.gz"
  sha256 "6120bdc3e5ee45ac05a55016355524c2532c3de9f62b945132b723ddf0d7604a"
  license any_of: ["MIT", "LGPL-2.1-only"]
  compatibility_version 1
  head "https://github.com/axboe/liburing.git", branch: "master"

  bottle do
    manifest_sha256 "e71e9b5768628dac657e91b52492d808aeba02ded54520c06f95b7900867fbeb"
    sha256 cellar: :any, arm64_linux:  "b93b97c6c37618c1d967cc45c133d53f68029b543cd234288056d8bae47025ed"
    sha256 cellar: :any, x86_64_linux: "66b1f09f573f1e08770a4c0992585bae478051d3d853f96e51e3da77907cd14c"
  end

  depends_on :linux

  deny_network_access!

  def install
    # not autotools based configure, so std_configure_args is not suitable
    system "./configure", "--prefix=#{prefix}", "--libdir=#{lib}", "--mandir=#{man}"
    system "make"
    system "make", "install"
  end

  test do
    # io_uring_queue_init test is required to modify sysctl options or run as root
    # and so it is expected to fail in general
    (testpath/"test.c").write <<~C
      #include <liburing.h>
      #include <stdio.h>
      #include <string.h>

      int main() {
        struct io_uring ring;

        int ret = io_uring_queue_init(1, &ring, 0);
        if (ret < 0) {
          fprintf(stderr, "queue_init: %s", strerror(-ret));
          return 1;
        }

        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{opt_lib}", "-luring", "-o", "test"
    assert_match "queue_init: Operation not permitted", shell_output("./test 2>&1", 1)
  end
end
