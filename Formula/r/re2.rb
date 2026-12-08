class Re2 < Formula
  desc "Alternative to backtracking PCRE-style regular expression engines"
  homepage "https://github.com/google/re2"
  url "https://github.com/google/re2/releases/download/2026-12-08/re2-2026-12-08.tar.gz"
  sha256 "d1f900f69d85bf46f5c3245b447d19f1830cc0d965bc8a5554545489d5244e0e"
  license "BSD-3-Clause"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/google/re2.git", branch: "main"

  livecheck do
    url :stable
    regex(/^(\d{4}-\d{2}-\d{2})$/i)
  end

  bottle do
    manifest_sha256 "df58a67a219a261921b71ebf7087f860940178fed0ffad1e4499842e6bc6b642"
    sha256 cellar: :any, arm64_golden_gate: "e48197d1a9849e09715029b1afa146d6f88c2f1fd4d0ee3181142b85cc787e7d"
    sha256 cellar: :any, arm64_tahoe:       "cd6a07490f747acf74b9f897a01d007870347f97a6245f6bf8582ebc3732f5c7"
    sha256 cellar: :any, arm64_sequoia:     "b71330725c339d6ff7ac93df15317cfc40b29f5fb8030f380a12e483f7814907"
    sha256 cellar: :any, arm64_linux:       "278341e81f3bec3bac6069c1d48555167218da0a17128145022bbd19ec44a5c6"
    sha256 cellar: :any, x86_64_linux:      "fcba29cce4e3c77db9e424e982c0d23865666b203a9c2bd05477420a5e3bf5b0"
  end

  depends_on "cmake" => :build
  depends_on "abseil"

  deny_network_access!

  def install
    # Build and install static library
    system "cmake", "-S", ".", "-B", "build-static",
                    "-DRE2_BUILD_TESTING=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build-static"
    system "cmake", "--install", "build-static"

    # Build and install shared library
    system "cmake", "-S", ".", "-B", "build-shared",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DRE2_BUILD_TESTING=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build-shared"
    system "cmake", "--install", "build-shared"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <re2/re2.h>
      #include <assert.h>
      int main() {
        assert(!RE2::FullMatch("hello", "e"));
        assert(RE2::PartialMatch("hello", "e"));
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test",
                    "-I#{include}", "-L#{lib}", "-lre2"
    system "./test"
  end
end
