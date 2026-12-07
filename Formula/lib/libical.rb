class Libical < Formula
  desc "Implementation of iCalendar protocols and data formats"
  homepage "https://libical.github.io/libical/"
  url "https://github.com/libical/libical/releases/download/v4.0.9/libical-4.0.9.tar.gz"
  sha256 "7f3769bc420694630b81bd0a49a7031efabaca78d6b797afd276ab8f045b1e58"
  license any_of: ["LGPL-2.1-or-later", "MPL-2.0"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "09497b92c89276840ef9ba67f52842f57b7e3d185e993d44d90ab544fdef7f7a"
    sha256 cellar: :any, arm64_golden_gate: "5607a71ad2f46c010ca2a4cb546fd8d08e0f33136b601ac6073c7c363105882e"
    sha256 cellar: :any, arm64_tahoe:       "8ff6bd2f15462885aea5c975d1d3bd6a6e1f46b6084d81bb861e0cfcc4339d1f"
    sha256 cellar: :any, arm64_sequoia:     "7aeb4d0bea445cac14877f108abaed9f0e23a274e093b7d24be388d152bbe3da"
    sha256 cellar: :any, arm64_linux:       "e958db055c11fbd9dd35d671b2cc79ceef8f0229d37aedd39b171124a6330df4"
    sha256 cellar: :any, x86_64_linux:      "d88f5db665b6847657cb749fb65abfd76675c63bb7357f54a35105ac418e96d1"
  end

  depends_on "cmake" => :build
  depends_on "gobject-introspection" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "icu4c@79"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    args = %W[
      -DCMAKE_DISABLE_FIND_PACKAGE_BerkeleyDB=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DLIBICAL_GLIB_BUILD_DOCS=OFF
      -DLIBICAL_JAVA_BINDINGS=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #define LIBICAL_GLIB_UNSTABLE_API 1
      #include <libical-glib/libical-glib.h>
      int main(int argc, char *argv[]) {
        ICalParser *parser = i_cal_parser_new();
        return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lical-glib",
                   "-I#{formula_opt_include("glib")}/glib-2.0",
                   "-I#{formula_opt_lib("glib")}/glib-2.0/include"
    system "./test"
  end
end
