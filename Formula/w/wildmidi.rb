class Wildmidi < Formula
  desc "Simple software midi player"
  homepage "https://github.com/Mindwerks/wildmidi"
  url "https://github.com/Mindwerks/wildmidi/archive/refs/tags/wildmidi-0.5.1.tar.gz"
  sha256 "9cb867e5df71587a78f518af7f60aa478809a756acf593115c9d5af196f4af68"
  license all_of: ["GPL-3.0-only", "LGPL-3.0-only"]
  compatibility_version 1

  bottle do
    manifest_sha256 "392c26ecc0336c4630e1cfe4cc7d8c7660ae37fa528d3014d021cd61ee700bb2"
    sha256 cellar: :any, arm64_golden_gate: "cc9d7746af25a4d9d3ea36a13ed1fcc6213d94fca78e65d515bbd4ac10a761fe"
    sha256 cellar: :any, arm64_tahoe:       "d9382be3da44e84cd8b117010f6bc450d34825113467716790cd5479d65c8aba"
    sha256 cellar: :any, arm64_sequoia:     "005df55bc6a6fb674fab56513b4bca1767e2170cf02235e9fe63eedb45e40c87"
    sha256 cellar: :any, arm64_linux:       "9e5fe31c1ce8a4d691d50572b765372e9e1f100d064382f9d7efa91f867a268d"
    sha256 cellar: :any, x86_64_linux:      "61e63887cbfd429518e8f586e019f0e36dad1c791ef22567f47d620bf7d3c7fa"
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
