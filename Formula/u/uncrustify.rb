class Uncrustify < Formula
  desc "Source code beautifier"
  homepage "https://uncrustify.sourceforge.net/"
  url "https://github.com/uncrustify/uncrustify/archive/refs/tags/uncrustify-0.84.0.tar.gz"
  sha256 "598d8a47b2d4e162e8466d61dccfd62f72a9f3a74e58318bfc99b1d187d13733"
  license "GPL-2.0-or-later"
  head "https://github.com/uncrustify/uncrustify.git", branch: "master"

  bottle do
    manifest_sha256 "e6eed0bea0d55dd5df7ae935e7e47e174c8bcb8c13ae80cf1c461f89e782e49f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "419002ec4194d7315282dca2f00f3df03ba370e7f6b1db4adccdbd24256094b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c789a9eb041756728c6990bfb629ccc7538d7774c3de6c93501ed23c2eb479b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97498e3de7372c9b2693b86a85dbdd617b908f56b6f55094a76086ef46d47033"
    sha256 cellar: :any,                 arm64_linux:       "cb15e12da8f0ce99631be532567a8a802ad4e1324147a03be1d3e9dbd4f926c2"
    sha256 cellar: :any,                 x86_64_linux:      "c8a521969be32e94fd413c21cc3564f3dda5563fc7355e05ff1ec756adf9d6ec"
  end

  depends_on "cmake" => :build
  uses_from_macos "python" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    doc.install (buildpath/"documentation").children
  end

  test do
    (testpath/"t.c").write <<~C
      #include <stdio.h>
      int main(void) {return 0;}
    C

    expected = <<~C
      #include <stdio.h>
      int main(void) {
      \treturn 0;
      }
    C

    system bin/"uncrustify", "-c", doc/"htdocs/default.cfg", "t.c"
    assert_equal expected, (testpath/"t.c.uncrustify").read
  end
end
