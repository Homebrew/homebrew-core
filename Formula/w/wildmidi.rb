class Wildmidi < Formula
  desc "Simple software midi player"
  homepage "https://github.com/Mindwerks/wildmidi"
  url "https://github.com/Mindwerks/wildmidi/archive/refs/tags/wildmidi-0.5.2.tar.gz"
  sha256 "7a8e1948419ab53bca5f4e1c39f8e52ec1f9159fa77021d576b9abb6d6e452a6"
  license all_of: ["GPL-3.0-only", "LGPL-3.0-only"]
  compatibility_version 1

  bottle do
    manifest_sha256 "c69734a19d3afcf001b14cba0d7ecf79f007b1a9c2836dd6897cb3f1430ef2d8"
    sha256 cellar: :any, arm64_golden_gate: "df3e5e281ee3d0db9a87defb7a51add6e11686f70e09e4b91da4d89a4a21c1d9"
    sha256 cellar: :any, arm64_tahoe:       "3ce1f8642fc0f58f58151c934305f9eff94f43a0852e54e8ff9b145865468e0c"
    sha256 cellar: :any, arm64_sequoia:     "b4b3e135e742e4513d9ce11951f01317f95aaf74d95e9ad131a950535ca71ccf"
    sha256 cellar: :any, arm64_linux:       "90c306939c70092769c5cbc4b97dcf581dc6e919d309479a66c36efeb3ab4047"
    sha256 cellar: :any, x86_64_linux:      "45fb0b25d8c67c367e5b2d61d78663fdeb5ee5d85d0652e61a6fc5d8c31dc835"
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
