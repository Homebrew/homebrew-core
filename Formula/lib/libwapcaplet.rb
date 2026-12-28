class Libwapcaplet < Formula
  desc "String internment library"
  homepage "https://www.netsurf-browser.org/projects/libwapcaplet/"
  url "https://download.netsurf-browser.org/libs/releases/libwapcaplet-0.4.4-src.tar.gz"
  sha256 "d9cb3585504c3063265226917bd3c17d49f13148e709f236810bee7f13346b61"
  license "MIT"
  compatibility_version 1
  head "git://git.netsurf-browser.org/libwapcaplet.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libwapcaplet[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "408d93cd07a77f9bdd122e2d9b0b8861bdc66d149548bbf3332cb02f59bf72d8"
    sha256 cellar: :any, arm64_golden_gate: "2fd42c74c0efc36ddacb9ab9fc6bda06d14000e65f30bf5f02923c1b6bd6c5f7"
    sha256 cellar: :any, arm64_tahoe:       "88dbb70a7741d4631abb893aaf2c76ad7c6c4d9fedd09d4f125b2c3b92300c16"
    sha256 cellar: :any, arm64_sequoia:     "57ea1002249fef8f83d11db36fcaaf4781104ca10d2d80922f3d3cb80eafc3b9"
    sha256 cellar: :any, arm64_linux:       "51593dfa98b99f16104cf054c4e8f3e648c58afa987ab86bee47251a1c3a501f"
    sha256 cellar: :any, x86_64_linux:      "f27f9d35032e9ca9cd7278cbd05f35832b5f4e8b48b4b73c23d0ba9372def85a"
  end

  depends_on "netsurf-buildsystem" => :build

  deny_network_access!

  def install
    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
    system "make", "install", "COMPONENT_TYPE=lib-static", *args
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <libwapcaplet/libwapcaplet.h>

      int main() {
          lwc_error rc;

          lwc_string *str;
          rc = lwc_intern_string("Hello world!", 12, &str);
          if (rc != lwc_error_ok) return 1;

          printf("%.*s", (int) lwc_string_length(str), lwc_string_data(str));
          lwc_string_destroy(str);
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lwapcaplet", "-o", "test"
    assert_equal "Hello world!", shell_output(testpath/"test")
  end
end
