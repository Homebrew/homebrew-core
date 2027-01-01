class GumboParser < Formula
  desc "C99 library for parsing HTML5"
  homepage "https://codeberg.org/gumbo-parser/gumbo-parser"
  url "https://codeberg.org/gumbo-parser/gumbo-parser/archive/0.14.2.tar.gz"
  sha256 "69a9b706da7f0f66b646d4a6e115d33bf99ae208c18ce12029eded6d44e19e65"
  license "Apache-2.0"
  compatibility_version 2

  bottle do
    manifest_sha256 "5713ce60b2ca4ae481d53e2a8364c409aa89c1875921ec3f851a1632c9551eb0"
    sha256 cellar: :any, arm64_golden_gate: "161e33e42046cccbcb4722034fafb1c5fd689bb1f70d11db8d834d13fa95a04f"
    sha256 cellar: :any, arm64_tahoe:       "b772e0f6114041b5689a2d7b2ee9a7242f702b5bd0a55c16c5ab296adcd5ece4"
    sha256 cellar: :any, arm64_sequoia:     "cab9b7604c7e9a5916590d2d8bd05f6f8ba344fbd406ecd4e4fb7b87099a0d6e"
    sha256 cellar: :any, arm64_linux:       "b52f72adddd0d729a3d4b33d67aac21d11ad251fa4e9829192fe821c43d11d51"
    sha256 cellar: :any, x86_64_linux:      "82a04990ef9647b64c0276f1741d21b9f3cb4de8ea760495c3c41027f6882b08"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  deny_network_access!

  def install
    system "./autogen.sh"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "gumbo.h"

      int main() {
        GumboOutput* output = gumbo_parse("<h1>Hello, World!</h1>");
        gumbo_destroy_output(&kGumboDefaultOptions, output);
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-L#{lib}", "-lgumbo", "-o", "test"
    system "./test"
  end
end
