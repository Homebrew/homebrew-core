class Libdom < Formula
  desc "Implementation of the W3C DOM"
  homepage "https://www.netsurf-browser.org/projects/libdom/"
  url "https://download.netsurf-browser.org/libs/releases/libdom-0.5.0-src.tar.gz"
  sha256 "2ec188825fb65d910176223935707d54f562a0df3a5a2799ac37963be0a3e819"
  license "MIT"
  compatibility_version 2

  livecheck do
    url "https://download.netsurf-browser.org/libs/releases/"
    regex(/href=.*?libdom[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "466cc9e23fe1b4a96a715cd71064652e231e77676a9ef2d5b4d249b5fd11310f"
    sha256 cellar: :any, arm64_golden_gate: "c4ec3177ea81d819da17ea2cb8fc551a0b4ad4b575104179595c7d3235d1066c"
    sha256 cellar: :any, arm64_tahoe:       "b72271280748ddce4a190a11a9fa0f92d083cd4067c0b6d6b19b1b934976ba6c"
    sha256 cellar: :any, arm64_sequoia:     "80a9f22af7b1507779b7032e95daeb4a2e20b3b7bd147e42caa776db9e7caf5f"
    sha256 cellar: :any, arm64_linux:       "462003034da0079dfdedb8d4048796a8065ef4dd7d87c2e18be1b4e0f8317804"
    sha256 cellar: :any, x86_64_linux:      "d15068004b702b22f681441c691913b24b9865937b9adae2844d8df3a1f8d555"
  end

  depends_on "netsurf-buildsystem" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libhubbub"
  depends_on "libparserutils"
  depends_on "libwapcaplet"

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
      #include <dom/dom.h>
      #include <stdint.h>

      int main() {
        const uint8_t *data = (const uint8_t *)"test";
        dom_string *str;
        dom_exception ex = dom_string_create(data, 4, &str);
        return ex == DOM_NO_ERR ? 0 : 1;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libdom").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
