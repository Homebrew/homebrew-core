class Cahute < Formula
  desc "Library and set of utilities to interact with Casio calculators"
  homepage "https://cahute.org/"
  url "https://ftp.cahute.org/releases/cahute-0.8.tar.gz"
  sha256 "df75fc1d487972bb52d65260ea3ffbb0c1c1c7938699989a9a57d444864194dc"
  license "CECILL-2.1"
  head "https://gitlab.com/cahute/cahute.git", branch: "develop"

  livecheck do
    url "https://ftp.cahute.org/releases/"
    regex(/href=.*?cahute[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6c43b2b90c2de0db95c9a2037f94835e23cc9f746fab47fcf5c37e701e7d6175"
    sha256 cellar: :any, arm64_golden_gate: "bdef480518945141ed480e3cbae283f60a09208c4b69bc21385672273a4f1f47"
    sha256 cellar: :any, arm64_tahoe:       "18b0d22ae3b580826a6e86d433307c0177e96554e48ca7993933197881deec59"
    sha256 cellar: :any, arm64_sequoia:     "cbab735dbec329721208c7436eb71c7a8eee38bfa0d98b535b1115e91d454b6e"
    sha256 cellar: :any, arm64_linux:       "9ccfbd6845bbb7b90e69a65070b35c5aa2f09c608eb2a4fe4d7a1186f09ba0ae"
    sha256 cellar: :any, x86_64_linux:      "87a3c84df95cf35178eef7289082a284fde6cc520e465cc0c2e3d5c43546d0ec"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "python@3.15" => :build
  depends_on "libusb"
  depends_on "sdl3"

  deny_network_access!

  def install
    args = %W[
      -DCAHUTE_SHARED=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DPython3_EXECUTABLE=#{python3}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Assume that there is no calculator connected while testing
    assert_match "Could not connect to the calculator.", shell_output("#{bin}/p7 idle 2>&1", 1)
    assert_match "Could not connect to the calculator.", shell_output("#{bin}/p7screen 2>&1", 1)
    assert_match "Could not connect to the calculator.", shell_output("#{bin}/xfer9860 -i 2>&1", 1)

    # No calculator is connected, so this will also fail. Any test file will do.
    shell_output("#{bin}/p7os flash #{test_fixtures "test.ico"} 2>&1", 1)

    # Taken from https://cahuteproject.org/developer-guides/detection/usb.html
    (testpath/"usb-detect.c").write <<~'C'
      #include <stdio.h>
      #include <cahute.h>

      int my_callback(void *cookie, cahute_usb_detection_entry const *entry) {
          char const *type_name;

          switch (entry->cahute_usb_detection_entry_type) {
          case CAHUTE_USB_DETECTION_ENTRY_TYPE_SERIAL:
              type_name =
                  "Serial calculator (fx-9860G, Classpad 300 / 330 (+) or "
                  "compatible)";
              break;

          case CAHUTE_USB_DETECTION_ENTRY_TYPE_SCSI:
              type_name = "UMS calculator (fx-CG, fx-CP400+, fx-GIII)";
              break;

          default:
              type_name = "(unknown)";
          }

          printf("New entry data\n");
          printf("- Type: %s\n", type_name);

          return 0;
      }

      int main(void) {
          cahute_context *context;
          int err;

          err = cahute_create_context(&context);
          if (err) {
              fprintf(
                  stderr,
                  "cahute_create_context() has returned error %s.\n",
                  cahute_get_error_name(err)
              );
              return 1;
          }

          err = cahute_detect_usb(context, &my_callback, NULL);
          if (err)
              fprintf(stderr, "Cahute has returned error 0x%04X.\n", err);

          cahute_destroy_context(context);
          return 0;
      }
    C

    pkg_config_cflags = shell_output("pkg-config --cflags --libs cahute-#{version.major_minor} libusb-1.0").strip.split
    system ENV.cc, "usb-detect.c", *pkg_config_cflags, "-o", "usb-detect"
    system "./usb-detect"
  end
end
