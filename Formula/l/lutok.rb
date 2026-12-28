class Lutok < Formula
  desc "Lightweight C++ API for Lua"
  homepage "https://github.com/freebsd/lutok"
  url "https://github.com/freebsd/lutok/releases/download/lutok-0.7.2/lutok-0.7.2.tar.gz"
  sha256 "67e1fdb713dca09ac480fe01da6dce5303e6f5b61306b470f308c5cedc1a938a"
  license "BSD-3-Clause"
  compatibility_version 2
  head "https://github.com/freebsd/lutok.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1f80b20b95a36e67be96e56471b445d4ab3c43dc6253ead773da7b7eebd7806f"
    sha256 cellar: :any, arm64_golden_gate: "923659f8ce20b691c73d3a625ae0fbeb20667e4c02035976add4db00f817cfa3"
    sha256 cellar: :any, arm64_tahoe:       "64babc4933752e7a6a51900454d81453d91e3f6a723a4697c6f2d69ac3d745f7"
    sha256 cellar: :any, arm64_sequoia:     "48514dec3c8c931d4d9228e667ae25ad242173f05f3c18a2199558d8e543ce01"
    sha256 cellar: :any, arm64_linux:       "53d3ce8eb6c49ce5475c63c8ad513532b0f1ea1022d741ef2274fe986aaff6a3"
    sha256 cellar: :any, x86_64_linux:      "258061936d431eb89aa15d5e94781cce37c70350c4e8664fd4d13eb5c6ce48f2"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => [:build, :test]

  depends_on "lua"

  deny_network_access!

  def install
    system "glibtoolize", "--force", "--install"
    system "autoreconf", "--force", "--install", "--verbose"

    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    ENV.deparallelize
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <lutok/state.hpp>
      #include <iostream>
      int main() {
          lutok::state lua;
          lua.open_base();
          lua.load_string("print('Hello from Lua')");
          lua.pcall(0, 0, 0);
          return 0;
      }
    CPP

    flags = shell_output("pkgconf --cflags --libs lutok").chomp.split
    system ENV.cxx, "test.cpp", "-std=c++11", "-o", "test", *flags
    system "./test"
  end
end
