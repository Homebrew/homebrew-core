class Libsvgtiny < Formula
  desc "Implementation of SVG Tiny"
  homepage "https://www.netsurf-browser.org/projects/libsvgtiny/"
  url "https://download.netsurf-browser.org/libs/releases/libsvgtiny-0.1.9-src.tar.gz"
  sha256 "0d2ccaed79d65c7eb593f5f11ea905ccb765510b3dfbcba4cfe78152b5f813e6"
  license "MIT"

  livecheck do
    url "https://download.netsurf-browser.org/libs/releases/"
    regex(/href=.*?libsvgtiny[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "c3c39951f3fb20428a66b2d4bf7ab7161eeee61acde648d54c81c3bd7efad1e6"
    sha256 cellar: :any, arm64_golden_gate: "cbea00a6e903e2148d34ef309de5a324b89bd7da87725aa23ba2b3cfbe3847a5"
    sha256 cellar: :any, arm64_tahoe:       "6b980c5137c76f4e101e70f01e32cc5b81c409b40b1258c0057a5e26a97d3669"
    sha256 cellar: :any, arm64_sequoia:     "b767c231499b7c422fdc269e1fc5aa894253ecac6aaa8a096275b9b93b77c2cb"
    sha256 cellar: :any, arm64_linux:       "51318480d37ac98411cdad96268c1e12fb125adf7b3a3cd618837ff5decec15d"
    sha256 cellar: :any, x86_64_linux:      "fd31b11d472b95b6942ed2204b175682589d8ebe1ece52877e52acd22307441e"
  end

  depends_on "netsurf-buildsystem" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libdom"
  depends_on "libhubbub"
  depends_on "libparserutils"
  depends_on "libwapcaplet"

  uses_from_macos "gperf" => :build
  uses_from_macos "expat"

  deny_network_access!

  def install
    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <sys/types.h>
      #include <sys/stat.h>
      #include <unistd.h>
      #include <stdlib.h>
      #include <svgtiny.h>

      int main(int argc, char *argv[]) {
        FILE *fd;
        struct stat sb;
        char *buffer;
        size_t size, n;
        struct svgtiny_diagram *diagram;
        svgtiny_code code;

        if (argc != 2) {
          printf("Usage: %s FILE\\n", argv[0]);
          return 1;
        }

        fd = fopen(argv[1], "rb");
        if (!fd) {
          perror(argv[1]);
          return 1;
        }

        if (stat(argv[1], &sb)) {
          perror(argv[1]);
          return 1;
        }
        size = sb.st_size;

        buffer = malloc(size);
        if (!buffer) {
          printf("Unable to allocate %lld bytes\\n",
                          (long long) size);
          return 1;
        }

        n = fread(buffer, 1, size, fd);
        if (n != size) {
          perror(argv[1]);
          return 1;
        }

        fclose(fd);

        diagram = svgtiny_create();
        if (!diagram) {
          printf("svgtiny_create failed\\n");
          return 1;
        }

        code = svgtiny_parse(diagram, buffer, size, argv[1], 1000, 1000);
        switch (code) {
        case svgtiny_OK:
          printf("svgtiny_OK");
          break;
        case svgtiny_OUT_OF_MEMORY:
          printf("svgtiny_OUT_OF_MEMORY");
          break;
        case svgtiny_LIBDOM_ERROR:
          printf("svgtiny_LIBDOM_ERROR");
          break;
        case svgtiny_NOT_SVG:
          printf("svgtiny_NOT_SVG");
          break;
        case svgtiny_SVG_ERROR:
          printf("svgtiny_SVG_ERROR: line %i: %s",
                          diagram->error_line,
                          diagram->error_message);
          break;
        default:
          printf("unknown svgtiny_code %i", code);
          break;
        }
        printf("\\n");

        free(buffer);
        svgtiny_free(diagram);

        return code;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libsvgtiny").chomp.split
    system ENV.cc, testpath/"test.c", "-o", "test", *flags
    assert_equal "svgtiny_OK", shell_output("./test #{test_fixtures("test.svg")}").chomp
  end
end
