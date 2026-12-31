class Codec2 < Formula
  desc "Open source speech codec"
  homepage "https://github.com/drowe67/codec2"
  # Linked from https://freedv.org/
  url "https://github.com/drowe67/codec2/archive/refs/tags/2.0.0.tar.gz"
  sha256 "c2e7d9904bb1be4916ca551b61da615fc20c326116749e219962829c16e31c70"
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
    manifest_sha256 "7640912d7b664aa663e6673bc151bf8e4b60aface524ca07dea1bd0affa3f474"
    sha256 cellar: :any, arm64_golden_gate: "0fecb27a16ee75f7f7db1d42f6cb89542250e3663e84284df381999d1b2fce15"
    sha256 cellar: :any, arm64_tahoe:       "aace0cf28e372c112a137bd87b0dba1a941a890115c40b1509ab36cca2235559"
    sha256 cellar: :any, arm64_sequoia:     "0dfdb994e5b63cabe9bf643fe728007286ea6c0d0f35c72cb433cc3324e17aa4"
    sha256 cellar: :any, arm64_linux:       "e48105c0965cb4991cd8de05e8253f9902fb430568016343a700f4e3a7c0dc70"
    sha256 cellar: :any, x86_64_linux:      "00d9470052edea3077ea681b4029647bf531c17182cc9a8fdfafa9e3153abd73"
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
