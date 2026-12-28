class Libcss < Formula
  desc "CSS parser and selection engine"
  homepage "https://www.netsurf-browser.org/projects/libcss/"
  url "https://download.netsurf-browser.org/libs/releases/libcss-0.9.3-src.tar.gz"
  sha256 "47f89bd089f67ff81d9c8d19ea1d45071b767f4f364fdfff6e25fd9d1e39e6f7"
  license "MIT"
  compatibility_version 1
  head "git://git.netsurf-browser.org/libcss.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libcss[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "f8325ba768f1fb0482209c41fedcc7549a6cba1201889c9fedcdea53c361dab4"
    sha256 cellar: :any, arm64_golden_gate: "f0672492dbcc96b25d1e668cda8af4fadbdfb868ab6287b326e98034a4cd8733"
    sha256 cellar: :any, arm64_tahoe:       "2957135c0f013c890fc02ee9607c9edf5a1472436999d82ad620fcab5992e7ef"
    sha256 cellar: :any, arm64_sequoia:     "a0b8b6a308d1cad88db02374f5f8920afac632c1bbadcbe741778c9dc91e268d"
    sha256 cellar: :any, arm64_linux:       "4269f3b76ce191027f4fa6a6fda4034d68baf06050cd72223bbde2881e122ce5"
    sha256 cellar: :any, x86_64_linux:      "08d9a6d9606e1876af29c534def46592d3898955a76c97f7e801821bce733b4b"
  end

  depends_on "netsurf-buildsystem" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libparserutils"
  depends_on "libwapcaplet"

  deny_network_access!

  def install
    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
  end

  test do
    (testpath/"test.css").write <<~CSS
      body {
        background-color: #FFFFFF;
      }
    CSS

    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <libcss/libcss.h>

      int main() {
        css_error error;
        css_select_ctx *ctx;

        error = css_select_ctx_create(&ctx);
        if (error != CSS_OK) {
          return 1;
        }

        css_select_ctx_destroy(ctx);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libcss").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
