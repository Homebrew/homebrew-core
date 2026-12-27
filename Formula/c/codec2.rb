class Codec2 < Formula
  desc "Open source speech codec"
  homepage "https://github.com/drowe67/codec2"
  # Linked from https://freedv.org/
  url "https://github.com/drowe67/codec2/archive/refs/tags/1.3.0.tar.gz"
  sha256 "dce41072b0ae047c2037bdbeb5237e9ca7a7ac2738723a20f8f872f052123ff5"
  license "LGPL-2.1-only"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :git do |tags, regex|
      malformed_tags = ["v1.03"].freeze
      tags.map do |tag|
        next if malformed_tags.include?(tag)

        tag[regex, 1]
      end
    end
  end

  bottle do
    manifest_sha256 "c1fbe20af379fc4fdd5c484704e356e2689208c6bbba4c5be8a6cde5d76c83cb"
    sha256 cellar: :any, arm64_golden_gate: "f739fdf54c7f1a3adf7a4623599accb87ed194b988731be44075c986ab946f48"
    sha256 cellar: :any, arm64_tahoe:       "4a74efedadacfa5c9c0f7d2ae4f577e5ecf7862bb3bfe4ba4c8457c9cdcfcd1c"
    sha256 cellar: :any, arm64_sequoia:     "037c356b1e854a635677179604b842167065aae86e8a68be5a82193f30562834"
    sha256 cellar: :any, arm64_linux:       "f4c9d1f195db4a2fdec9f1c9612dbb648a13f08541b31f2fd5a99a60bce54fe7"
    sha256 cellar: :any, x86_64_linux:      "18634a9dc84adb208b3d45a70b4ea080bd654acfb7db94a3c3822c05ff93c32a"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args,
                    "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-rpath,#{rpath}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bin.install "build/demo/c2demo"
    bin.install Dir["build/src/c2*"]
  end

  test do
    # 8 bytes of raw audio data (silence).
    (testpath/"test.raw").write([0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00].pack("C*"))
    system bin/"c2enc", "2400", "test.raw", "test.c2"

    (testpath/"test.c").write <<~C
      #include <codec2.h>
      int main(void) {
        struct CODEC2 *c2 = codec2_create(CODEC2_MODE_3200);
        if (!c2) return 1;
        codec2_destroy(c2);
        return 0;
      }
    C
    flags = shell_output("pkgconf --cflags --libs codec2").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
