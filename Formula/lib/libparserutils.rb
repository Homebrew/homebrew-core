class Libparserutils < Formula
  desc "Library for building efficient parsers"
  homepage "https://www.netsurf-browser.org/projects/libparserutils/"
  url "https://download.netsurf-browser.org/libs/releases/libparserutils-0.2.6-src.tar.gz"
  sha256 "8882a893ed9c330e9c50fc9506b0acd79c261cde30a0a060f26643c5505e83da"
  license "MIT"
  compatibility_version 1
  head "git://git.netsurf-browser.org/libparserutils.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libparserutils[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "df721334718757b157a3978cf2efc01cd9e7f41075626d0abf13ef5a817cc894"
    sha256 cellar: :any, arm64_golden_gate: "fca446e4cab16e7443a3b633f223052c48230b1e0559986133e3f8bae0a27627"
    sha256 cellar: :any, arm64_tahoe:       "6e89c846e56199fe8f1d8360cb7ad73455e290655702d648efdf03117e54f662"
    sha256 cellar: :any, arm64_sequoia:     "9220c7a1fbc99fceab4983d6b6f9e800c3bef6d7e7574b108bc6ede497146f5c"
    sha256 cellar: :any, arm64_linux:       "98514429973852990f50ddcaa0ddfcf87ea660460aadf974b70f2db87d8ac94e"
    sha256 cellar: :any, x86_64_linux:      "26ffff51607584993c06f149a5b9357df91db2bdefe2cf1c7f4cc24e4394c5d9"
  end

  depends_on "netsurf-buildsystem" => :build

  deny_network_access!

  def install
    ENV.append "LDFLAGS", "-liconv" if OS.mac?

    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
    system "make", "install", "COMPONENT_TYPE=lib-static", *args

    pkgshare.install "test"
    (pkgshare/"test/utils").install "src/utils/utils.h"
  end

  test do
    system ENV.cc, pkgshare/"test/cscodec-utf8.c", "-I#{include}", "-L#{lib}", "-lparserutils", "-o", "cscodec-utf8"
    output = shell_output("#{testpath}/cscodec-utf8 #{pkgshare}/test/data/cscodec-utf8/UTF-8-test.txt")
    assert_match "PASS", output
  end
end
