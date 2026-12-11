class Wildmidi < Formula
  desc "Simple software midi player"
  homepage "https://github.com/Mindwerks/wildmidi"
  url "https://github.com/Mindwerks/wildmidi/archive/refs/tags/wildmidi-0.5.1.tar.gz"
  sha256 "89d3230f75449283f4d8e5ab203e3abb937ecba8b854090384e08586b2676496"
  license all_of: ["GPL-3.0-only", "LGPL-3.0-only"]
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "ced67420bd541493fd9cb2ead195fc74d1f53e538db7d5161f970b57101e56d5"
    sha256 cellar: :any, arm64_golden_gate: "f1f69f84533d28ab2c324f96bebb1311f1f5d48b322efd021a89d4fe2431e554"
    sha256 cellar: :any, arm64_tahoe:       "34c592d60d1c424ada4290ab53c684f528a37fca3e661e71ef8f1cccb0c74cb4"
    sha256 cellar: :any, arm64_sequoia:     "fe7eefea03c20d2aae0eab7fbc0dadc63a75219e2b827bf522152e062bab16e3"
    sha256 cellar: :any, arm64_linux:       "0b1c84f76b270c1386cfc39e12bc8c6eadcae4926d239ee74a8dae62e600a87a"
    sha256 cellar: :any, x86_64_linux:      "b0077933d168cd9fa7ef31e8b84cf59ef5a6844f7d6bd15fb30844693fc0bef8"
  end

  depends_on "cmake" => :build

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, "-DCMAKE_INSTALL_RPATH=#{rpath}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <wildmidi_lib.h>
      #include <stdio.h>
      #include <assert.h>
      int main() {
        long version = WildMidi_GetVersion();
        assert(version != 0);
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lWildMidi"
    system "./a.out"
  end
end
