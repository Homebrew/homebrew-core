class Cahute < Formula
  desc "Library and set of utilities to interact with Casio calculators"
  homepage "https://cahute.org/"
  url "https://ftp.cahute.org/releases/cahute-0.7.tar.gz"
  sha256 "d74ec4d6ae52f707d9e9496a1205825bf0ce0cbf075825fe593cd8d050b95f52"
  license "CECILL-2.1"
  head "https://gitlab.com/cahute/cahute.git", branch: "develop"

  livecheck do
    url "https://ftp.cahute.org/releases/"
    regex(/href=.*?cahute[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "553c7da9d70c93187cbb92a9ad787b87bc80dd49373de4c3cf005e5d7b7d54d9"
    sha256 cellar: :any, arm64_golden_gate: "69250d93b8b6bcd0af3459606bd688a506d0989cabaa1e778eea8e2acec4adac"
    sha256 cellar: :any, arm64_tahoe:       "f8d9457dde7b07ce4e9b4d67dbcf76457142c363b4854a0e27529e6f425f6dc5"
    sha256 cellar: :any, arm64_sequoia:     "e4beb2ac14e89b0423602861d9c431df2076ac4d258fac9b6089aa7e332dffc3"
    sha256 cellar: :any, arm64_linux:       "7a174aae8a8126d7734534c6ae59a4d78c862e59a7e0ae333182d8d653752f44"
    sha256 cellar: :any, x86_64_linux:      "12e12307ac2366feb19440565026dda173fec1d106ae79f17247d140e2b17054"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "python@3.15" => :build
  depends_on "libusb"
  depends_on "sdl3"

  # Fix compilation failure on Darwin
  patch do
    url "https://gitlab.com/cahute/cahute/-/commit/8ed72dba3bf432d4ddd1489859ddd3e08a8382b5.diff"
    sha256 "003f38c18b629ae7d11d5eb4e3bd2c6325c26ff0a66f1af44e0a78cd5863229f"
    type :unofficial
    resolves "https://gitlab.com/cahute/cahute/-/merge_requests/200"
  end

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

    pkg_config_cflags = shell_output("pkg-config --cflags --libs cahute-0.7 libusb-1.0").strip.split
    system ENV.cc, "usb-detect.c", *pkg_config_cflags, "-o", "usb-detect"
    system "./usb-detect"
  end
end
