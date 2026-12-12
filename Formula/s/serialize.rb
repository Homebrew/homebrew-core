class Serialize < Formula
  desc "Single-header bitpacking serializer for C++ aimed at game networking"
  homepage "https://github.com/mas-bandwidth/serialize"
  url "https://github.com/mas-bandwidth/serialize/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "1da0781178dc36717165ac658c10696c37a4efd5fdfbefebcd08351214456cd5"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "67ee1d793b7444d624026139fcb756a2cd5723e35f9434fb4c2a90fa99adf73c"
    sha256 cellar: :any_skip_relocation, all: "8c9802c03e01837adc9c4ea069a5dce4eaa81fdb823bc4e3afb42fa7da69c4d7"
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
