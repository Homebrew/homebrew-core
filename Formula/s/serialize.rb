class Serialize < Formula
  desc "Single-header bitpacking serializer for C++ aimed at game networking"
  homepage "https://github.com/mas-bandwidth/serialize"
  url "https://github.com/mas-bandwidth/serialize/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "1da0781178dc36717165ac658c10696c37a4efd5fdfbefebcd08351214456cd5"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "c5ce5b97d45c83191d4007a4f87a10aa938de5d2af3e593f0c3b3038e0c466d0"
    sha256 cellar: :any_skip_relocation, all: "3f57fa10fb768b1572055c897a286828da80c2f0ca8e483710fd39578ba4ddfd"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DSERIALIZE_BUILD_TESTS=OFF", *std_cmake_args
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <serialize.h>
      int main()
      {
          uint8_t buffer[64];
          memset( buffer, 0, sizeof( buffer ) );
          serialize::WriteStream writer( buffer, 64 );
          uint32_t written = 12345;
          writer.SerializeBits( written, 14 );
          writer.Flush();
          serialize::ReadStream reader( buffer, writer.GetBytesProcessed() );
          uint32_t value = 0;
          reader.SerializeBits( value, 14 );
          return value == 12345 ? 0 : 1;
      }
    CPP
    system ENV.cxx, "test.cpp", "-I#{include}", "-o", "test"
    system "./test"
  end
end
