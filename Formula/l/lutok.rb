class Lutok < Formula
  desc "Lightweight C++ API for Lua"
  homepage "https://github.com/freebsd/lutok"
  url "https://github.com/freebsd/lutok/releases/download/lutok-0.7.1/lutok-0.7.1.tar.gz"
  sha256 "6a9a8b95515dee536d3ffc95f981f3060828eef543e2edfd54f795e7868a7455"
  license "BSD-3-Clause"
  compatibility_version 2
  head "https://github.com/freebsd/lutok.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "74badabf3afd1fa4cee68f89c5d5e8d992bd3f45d4560ee81b4201b5bd92952c"
    sha256 cellar: :any, arm64_golden_gate: "822aa20e6e7f5f22070e8c3478d4b75444f56b1c39b2771f3a3cb94b3e48d25a"
    sha256 cellar: :any, arm64_tahoe:       "27cf74055b3a16efe5394262bff61dd9b72ceb3275f6135533fe0c2538030181"
    sha256 cellar: :any, arm64_sequoia:     "9e175638bc78fd7ef76893bd256a8a80fabd8d001aaee785b14c8e06011828a5"
    sha256 cellar: :any, arm64_linux:       "7e1ef29bd167f2e7597715d4204160b3241dcf3b28e15f64335a5c64251332f1"
    sha256 cellar: :any, x86_64_linux:      "501b6c2c0832d4ba04f92fb6b6fc4bcb0428c16622388c8db9f22a9731776ea9"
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
