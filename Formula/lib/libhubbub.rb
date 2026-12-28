class Libhubbub < Formula
  desc "HTML parser library"
  homepage "https://www.netsurf-browser.org/projects/hubbub/"
  url "https://download.netsurf-browser.org/libs/releases/libhubbub-0.4.0-src.tar.gz"
  sha256 "1bb21d0941a34f7502629a50d57cc273a0f2e7ee2a32b8329d4efa980d25d598"
  license "MIT"
  compatibility_version 2
  head "git://git.netsurf-browser.org/libhubbub.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libhubbub[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "50ef98b5d45474bf9527fa82c6467cf4754db0aa5a95f31626f784320cceb59f"
    sha256 cellar: :any, arm64_golden_gate: "b03a147050373b8c83c8964c6e720035427112f5015c71938c44721fba80aa69"
    sha256 cellar: :any, arm64_tahoe:       "7c70faa615f1cf13647073601abdf4e29630276a95a1996bc6d564563e065cce"
    sha256 cellar: :any, arm64_sequoia:     "3e59ca22590e44e79c03a409d077c2e32a835b026c9385bd01792ee1ec465903"
    sha256 cellar: :any, arm64_linux:       "386489c3b5c6584b557cb598f26263967d50a6b5d79da23737f4a3923bf41688"
    sha256 cellar: :any, x86_64_linux:      "45b5c092b8bb8e1b45f655420d3657a74480f5ed76ac51644a0b8ecd2389df77"
  end

  depends_on "netsurf-buildsystem" => :build
  depends_on "pkgconf" => :build
  depends_on "libparserutils"

  uses_from_macos "gperf" => :build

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
      #include <hubbub/parser.h>

      int main() {
          hubbub_parser *parser;
          hubbub_error error;

          error = hubbub_parser_create("UTF-8", false, &parser);
          if (error != HUBBUB_OK) {
              return 1;
          }

          hubbub_parser_destroy(parser);
          return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lhubbub"
    system "./test"
  end
end
