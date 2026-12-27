class ApacheArrowGlib < Formula
  desc "GLib bindings for Apache Arrow"
  homepage "https://arrow.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz"
  mirror "https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz"
  sha256 "ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e"
  license "Apache-2.0"
  compatibility_version 4
  head "https://github.com/apache/arrow.git", branch: "main"

  livecheck do
    formula "apache-arrow"
  end

  bottle do
    manifest_sha256 "4ee2ecacdf804124364b58ac8bbc09081d1275e3a95c499e73820b129065ad27"
    sha256 cellar: :any, arm64_golden_gate: "289619df71729c86ed70f6660fca2de39e9a29a4bced8ceb5dc12ce96a0ab866"
    sha256 cellar: :any, arm64_tahoe:       "e9c75a9b32b6ac7bbb96d123948fecbd04653f6f6054d19e0baab969e43d470b"
    sha256 cellar: :any, arm64_sequoia:     "a4092107e715550b63506f343f743a0aef6c9b2480806539f56f6af3307c068d"
    sha256 cellar: :any, arm64_linux:       "14b871503031da40d9ac297e4e76254a41e897ef2b349eba408dd604ed041bf9"
    sha256 cellar: :any, x86_64_linux:      "9d43bc63974d4987e010b35b63e2fa576d5edd4ffa87010adff7b2a051c7b574"
  end

  depends_on "gobject-introspection" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "apache-arrow"
  depends_on "glib"

  deny_network_access!

  def install
    system "meson", "setup", "build", "c_glib", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <arrow-glib/arrow-glib.h>
      int main(void) {
        GArrowNullArray *array = garrow_null_array_new(10);
        g_object_unref(array);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs arrow-glib gobject-2.0").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
